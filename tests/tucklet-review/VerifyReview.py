"""Read-only review-package checks. No browser, cloud calls or file rewriting."""
import argparse
import ast
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import subprocess
from urllib.parse import unquote

from PIL import Image

ROOT=Path(__file__).resolve().parents[2]
NAME="NM001_Tucklet_Breathing_TR_0068_Candidate01"
EVIDENCE=ROOT/'docs/evidence'
PACKAGE=EVIDENCE/'assignment0069-review'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def read(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))


class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links=[]
        self.ids=[]
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        self.links += [attrs[k] for k in ('href','src') if k in attrs]
        if 'id' in attrs: self.ids.append(attrs['id'])


def main():
    checks=[]
    baseline=read(EVIDENCE/'assignment0069-baseline.json')
    assert baseline['head'].startswith('cc0d446') and baseline['branch']=='main'
    subprocess.run(['git','merge-base','--is-ancestor',baseline['head'],'HEAD'],cwd=ROOT,check=True)
    allowed={'README.md','docs/DECISION_LOG.md'}
    changed=[]
    for row in baseline['files']:
        if sha(ROOT/row['path'])!=row['sha256']:
            assert row['path'] in allowed,row['path']
            changed.append(row['path'])
    assert set(changed)==allowed
    checks.append(f"Preserved {len(baseline['files'])-len(changed)} tracked baseline files including all production source, FULLMAP, snapshots and animation assets")
    for row in baseline['concurrent']:
        assert sha(ROOT/row['path'])==row['sha256'],row['path']
    checks.append(f"Preserved all {len(baseline['concurrent'])} concurrent file hashes")
    audit=read(EVIDENCE/'assignment0069-render-audit.json')
    assert audit['savedAssets'] is False and audit['authoredKeys'] is False
    assert audit['hashesBefore']==audit['hashesAfter']
    for path,value in audit['hashesBefore'].items(): assert sha(ROOT/path)==value,path
    original,candidate=(audit['renders'][label] for label in ('original','candidate'))
    assert original['fingerprint']==candidate['fingerprint']=='05FEDE6E025AF501894DF328A756EDE16B6372DF9A9E5C11444F633DC42B7226'
    assert original['frontCamera']==candidate['frontCamera'] and original['sideCamera']==candidate['sideCamera']
    exported=read(EVIDENCE/'assignment0069-export-inspection.json')
    assert exported['hashesBefore']==exported['hashesAfter'] and exported['savedAssets'] is False
    for label,row in exported['exports'].items():
        assert sha(ROOT/row['path'])==exported['hashesAfter'][label]
        item=row['inspection']
        assert item['vertices']==1296 and item['triangles']==2572 and item['meshLoopClosureMaximum']==0
    assert exported['exports']['candidate']['inspection']['parentRelativeTranslationMaximum']['Puff']>0.06
    checks.append('Fresh read-only source and FBX audits preserve the approved fingerprint, supported candidate motion, loop closure and asset bytes')
    data=read(ROOT/f'assets/animations/{NAME}/{NAME}.json')
    provenance=read(EVIDENCE/'assignment0069-preview-provenance.json')
    assert provenance['candidateSha256']==sha(ROOT/provenance['candidateJson'])
    assert provenance['existingComparisonSha256']==sha(EVIDENCE/'assignment0068-source-motion.gif')
    assert provenance['authoredNewAnimation'] is False and len(provenance['renderInputs'])==192
    for label,dimensions in (('original','source'),('candidate','candidate')):
        frames=audit['renders'][label]['frames']
        assert [row['frame'] for row in frames]==list(range(1,97,2))
        for row in frames:
            wanted=data['dimensions'][row['frame']-1][dimensions]
            assert max(abs(a-b) for a,b in zip(row['rigDimensions'],wanted))<1e-5
    checks.append('All 96 measured action samples agree with the unchanged Candidate01 comparison data')
    atlases={view:Image.open(PACKAGE/f'{view}-frames.webp').convert('RGB') for view in ('front','side')}
    for image in atlases.values(): assert image.size==(6144,2304)
    for row in provenance['renderInputs']:
        index=(row['frame']-1)//2
        x=(index%8)*768+(384 if row['label']=='candidate' else 0)
        y=(index//8)*384
        tile=atlases[row['view']].crop((x,y,x+384,y+384))
        assert hashlib.sha256(tile.tobytes()).hexdigest().upper()==row['pixelSha256']
        source=ROOT/row['input']
        if source.exists(): assert sha(source)==row['sha256']
    checks.append('All 192 lossless atlas tiles exactly match recorded genuine render pixels')
    for path in ('original.gif','candidate.gif','depth-comparison.gif'):
        with Image.open(PACKAGE/path) as image:
            assert image.n_frames==48
            duration=0
            for frame in range(image.n_frames):
                image.seek(frame)
                duration+=image.info['duration']
            assert duration==4000
            assert image.info['loop']==0
    checks.append('All three standalone GIFs contain 48 genuine samples and an exact four-second presentation cycle')
    packed=json.loads((PACKAGE/'data.js').read_text().removeprefix('window.reviewData=').strip().removesuffix(';'))
    assert packed['times']==[(frame-1)/24 for frame in range(1,97,2)]
    for label in ('source','candidate'): assert packed['dimensions'][label]==[row[label] for row in data['dimensions']]
    neutral,peak=data['dimensions'][0],data['dimensions'][48]
    retention=(peak['candidate'][2]-neutral['candidate'][2])/(peak['source'][2]-neutral['source'][2])
    assert abs(retention-0.5963926304044752)<1e-12
    assert peak['source'][1]>neutral['source'][1] and peak['candidate'][1]<neutral['candidate'][1]
    checks.append('Timeline times, dimensions, 59.64 percent height retention and lost depth inflation are accurate')
    parser=Links()
    html=(PACKAGE/'index.html').read_text()
    parser.feed(html)
    assert len(parser.ids)==len(set(parser.ids))
    for path in parser.links:
        assert '://' not in path and not path.startswith('//'),path
        assert (PACKAGE/unquote(path.split('#')[0])).resolve().exists(),path
    for script in ('data.js','review.js'):
        subprocess.run(['node','--check',str(PACKAGE/script)],check=True,capture_output=True)
    checks.append('Every HTML link resolves locally, IDs are unique and both JavaScript files pass syntax checks')
    installer=(ROOT/'tests/tucklet-review/InstallReview.command.lua').read_text()
    payload=json.loads(re.search(r'payload.Value=\[==\[(.*?)\]==\]',installer,re.S).group(1))
    assert payload['frames']==[dict(time=row['time'],poses=row['poses']) for row in data['frames']]
    client=(ROOT/'tests/tucklet-review/PreviewReview.command.lua').read_text()
    assert 'localSequence=build(game.HttpService:JSONDecode(payload.Value),model)' in client
    assert 'poseCount==485' in client and 'localSequence.Frame_096.Time==4' in client
    assert 'math.abs(preview.Track.Length-4)>0.001' in client
    assert 'RegisterAnimationClip(sequence)' in client
    assert 'os.clock()+5' in client and 'ViewOffset or' in client
    checks.append('Studio commands embed all exact Candidate01 poses and require complete local construction with bounded load checks')
    runtime=read(EVIDENCE/'assignment0069-runtime.json')
    poses=runtime['verified-manual-poses'][0]
    assert poses['Neutral']['Length']==poses['Expansion']['Length']==4
    assert abs(poses['Expansion']['Bones']['Puff'][1]-data['frames'][48]['poses']['Puff'][1])<1e-6
    loops=runtime['final-loops'][0]
    assert loops['Status']=='Complete' and loops['Wraps']==2 and loops['Samples']>100
    assert loops['Elapsed']<12 and loops['BoneMaximumDelta']['Puff']>0.06
    for bone in ('Root','Corner_L','Corner_R','Carry'): assert loops['BoneMaximumDelta'][bone]==0
    assert loops['Final']['Pivot']==poses['Neutral']['Pivot']
    assert runtime['cleanup-client'][0]['RemainingTracks']==0
    assert runtime['cleanup-server'][0]==dict(RemovedReviewModel=True,RemovedData=True)
    assert 'Current Studio Mode: Edit' in runtime['cleanup-state'][0]
    checks.append('The shipped command procedure passes four-second loading, peak offsets, two bounded loops, fixed pivot and complete cleanup in real Play')
    startup=read(EVIDENCE/'assignment0069-startup-inspection.json')
    assert all(row['sourceMatchesIgnoringLineEndings'] and not row['hasAnimationStartup'] for row in startup)
    patch=ROOT/'docs/proposals/assignment0069-integration.diff'
    subprocess.run(['git','apply','--check','--whitespace=nowarn',str(patch)],cwd=ROOT,check=True,capture_output=True)
    assert not (ROOT/'src/server/CreatureAnimationConfig.lua').exists()
    assert not (ROOT/'src/server/CreatureAnimationService.lua').exists()
    assert 'TuckletIdleAnimationId = ""' in patch.read_text()
    checks.append('Root and embedded startup inspection agree, and the three-file integration proposal passes a dry run while remaining unapplied')
    for path in (ROOT/'tests/tucklet-review').glob('*.py'): ast.parse(path.read_text())
    checks.append('All new Python scripts parse successfully')
    manifest=EVIDENCE/'assignment0069-artifacts.json'
    if manifest.exists():
        for row in read(manifest): assert sha(ROOT/row['path'])==row['sha256'],row['path']
        checks.append('All recorded review-artifact SHA-256 hashes match')
    result=dict(packageVerdict='READY_FOR_USER_REVIEW',visualApproval='PENDING_USER',
        productionIntegration='NOT_APPLIED',browserUiValidation='NOT_RUN_FILE_URL_BLOCKED',
        baselinePreservedCount=len(baseline['files'])-len(changed),concurrentPreservedCount=len(baseline['concurrent']),
        checks=checks)
    for check in checks: print('PASS',check)
    print(f'{len(checks)} checks passed. This does not grant visual approval.')
    return result


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--output',type=Path)
    args=parser.parse_args()
    result=main()
    if args.output: args.output.write_text(json.dumps(result,indent=2)+'\n')
