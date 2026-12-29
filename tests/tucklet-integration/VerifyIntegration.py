"""Read-only Assignment 006.10 source, preservation and saved runtime checks."""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
EVIDENCE = ROOT/'docs/evidence'
ALLOWED = {'README.md','docs/DECISION_LOG.md','default.project.json','src/server/CollectionService.lua'}


def read(name):
    return json.loads((EVIDENCE/name).read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def vector(value):
    return value if isinstance(value,list) else [value[str(i)] for i in range(1,len(value)+1)]


def items(value):
    return value if isinstance(value,list) else list(value.values())


def verify():
    checks=[]
    baseline=read('assignment00610-baseline.json')
    assert baseline['head']=='e28929f5425b0a167b647d0e7030b18d5b90ba47'
    for row in baseline['files']:
        if row['path'] not in ALLOWED:
            assert sha(ROOT/row['path'])==row['sha256'],row['path']
    checks.append(f"Preserved {len(baseline['files'])-len(ALLOWED)} tracked baseline files including all original assets, Candidate01, FULLMAP, protected backups and persistence source")
    for row in baseline['concurrent']:
        assert sha(ROOT/row['path'])==row['sha256'],row['path']
    checks.append(f"Preserved all {len(baseline['concurrent'])} concurrent untracked file hashes and the tracked concurrent QA baseline")
    previous=subprocess.check_output(['git','show',baseline['head']+':src/server/CollectionService.lua'],cwd=ROOT).decode().replace('\r\n','\n')
    expected=previous.replace('local CreatureModel = require(script.Parent:WaitForChild("CreatureModel"))',
        'local CreatureModel = require(script.Parent:WaitForChild("CreatureModel"))\nlocal CreatureAnimationService = require(script.Parent:WaitForChild("CreatureAnimationService"))')
    expected=expected.replace('if model then model:Destroy() displays[key] = nil end',
        'if model then\n\t\tCreatureAnimationService.Stop(model)\n\t\tmodel:Destroy() displays[key] = nil\n\tend')
    expected=expected.replace('creature.Parent = Workspace\n','creature.Parent = Workspace\n\t\t\tCreatureAnimationService.Start(creature)\n')
    assert (ROOT/'src/server/CollectionService.lua').read_text()==expected
    checks.append('Collection changes consist solely of presentation-service import, spawn hook and cleanup hook')
    project=json.loads((ROOT/'default.project.json').read_text())
    path=project['tree']['ServerStorage']['NightmareAnimations']['TuckletIdleCandidate01']['$path']
    clip=ET.parse(ROOT/path).getroot().find("Item[@class='KeyframeSequence']")
    assert len(clip.findall("Item[@class='Keyframe']"))==97
    assert sum(1 for p in clip.iter('Item') if p.get('class')=='Pose')==485
    code=(ROOT/'tests/tucklet-integration/Install.command.lua').read_text()
    match=re.search(r'local frames = game.HttpService:JSONDecode\(\[==\[(.*?)\]==\]\)',code,re.S)
    payload=json.loads(match.group(1))
    for key,row in zip(clip.findall("Item[@class='Keyframe']"),payload):
        assert float(key.find("Properties/float[@name='Time']").text)==row['time']
        for pose in key.iter('Item'):
            if pose.get('class')!='Pose': continue
            name=pose.find("Properties/string[@name='Name']").text
            cf=pose.find("Properties/CoordinateFrame[@name='CFrame']")
            values=[float(cf.find(n).text) for n in ('X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22')]
            assert values==row['poses'][name]
    checks.append('Rojo maps the unchanged approved XML and all 485 installed poses exactly match its encoded values')
    data=read('assignment00610-runtime.json')
    r=data['Runtime']
    assert r['Status']=='Complete' and len(r['Cases'])==28 and all(x['Passed'] for x in r['Cases'])
    repeat=read('assignment00610-repeat-runtime.json')
    repeat=json.loads(repeat['content'][0]['text'])
    if isinstance(repeat,str): repeat=json.loads(repeat)
    assert repeat['Status']=='Complete' and len(repeat['Cases'])==28 and all(x['Passed'] for x in repeat['Cases'])
    checks.append('Two independent fresh Play sessions each pass all 28 regular-script lifecycle and injected-failure checks')
    o=data['Observation']
    assert o['Status']=='Complete' and o['Wraps']==3 and o['Samples']>=400 and o['Elapsed']<14
    assert o['MinimumTracks']==o['MaximumTracks']==1 and o['MaximumPivotDelta']==0
    assert o['BoneMaximumDelta']['Puff']>.05
    assert all(v==0 for k,v in o['BoneMaximumDelta'].items() if k!='Puff')
    assert o['Length']==4 and o['Looped'] and o['Priority']=='Enum.AnimationPriority.Idle'
    assert all(abs(vector(row['Puff'])[1])<.0001 for row in items(o['Seams']))
    checks.append(f"Actual client output has {o['Samples']} bone samples, three wraps, one track, moving Puff, fixed other bones and zero pivot drift")
    candidate=json.loads(next((ROOT/'assets/animations').glob('*/*.json')).read_text())
    samples=items(o['PhaseSamples']); errors=[]; repeats=[]
    for row in samples:
        frame=row['Time']*24;index=int(frame);alpha=frame-index
        a,b=(candidate['frames'][i]['poses']['Puff'] for i in (index,index+1))
        expected=[x+(y-x)*alpha for x,y in zip(a,b)]
        errors.append(max(abs(x-y) for x,y in zip(vector(row['Puff']),expected)))
    for index,a in enumerate(samples):
        for b in samples[index+1:]:
            if abs(a['Time']-b['Time'])<.0001:
                repeats.append(max(abs(x-y) for x,y in zip(vector(a['Puff']),vector(b['Puff']))))
    assert max(errors)<.001 and repeats and max(repeats)<.00001
    checks.append('Client transforms match Candidate01 within measured sampling/replication precision and repeated phases do not accumulate deformation')
    assert max(r['Loads'])<.05 and r['Config']['LoadTimeoutSeconds']==5 and r['Config']['FadeInSeconds']==.15
    weights=[s['Weight'] for s in r['FadeSamples']]
    assert weights[0]<.5 and weights[-1]>.999 and all(a<=b for a,b in zip(weights,weights[1:]))
    assert any(row['Elapsed']<.2 and row['Weight']>.999 for row in r['FadeSamples'])
    checks.append('Measured local startup fits the five-second bound and the 0.15-second fade reaches full weight monotonically')
    g=data['Gameplay']
    assert g['Initial']['State']['Coins']==100 and g['Hatch']['Ok'] and g['Hatch']['State']['Coins']==0
    assert g['Placement']['Ok'] and g['Placement']['State']['Rate']==1
    assert data['Income']['State']['Coins']>0 and data['Income']['State']['Rate']==1
    assert data['Alignment']['BottomGap']==0
    assert data['Replay']['Before']['State']==data['Replay']['Repeated']['State']
    assert data['PreStop']['Tracks']==1 and not data['PreStop']['RemainingFixtureModels']
    checks.append('Fresh hatch, 100-coin debit, placement, grounded alignment, continuing income, replay guard and fixture cleanup pass')
    assert all(row['Matches'] for row in data['SourceMatches'])
    for path,digest in data['TestedSourceSha256'].items(): assert sha(ROOT/path)==digest,path
    c=data['ClipConsistency']
    assert c['Frames']==97 and c['Poses']==485 and c['MaximumDecodedError']<1e-6
    assert data['Cleanup']['TestScriptRemoved'] and data['Cleanup']['TestModulesRemoved'] and data['Cleanup']['ProductionClipRetained']
    assert 'Current Studio Mode: Edit' in data['StudioState']
    checks.append('Tested Studio source matches root source, clip decoding agrees, test controls are removed and Studio is stopped')
    deadline=read('assignment00610-deadline.json')
    assert deadline['State']=='Failed' and deadline['LoadReturned'] and deadline['Tracks']==0
    assert 4.9<=deadline['FailedAt']<5.2 and 5.2<=deadline['FinishedAt']<7
    checks.append('The real five-second watchdog rejects an injected 5.2-second load and destroys its late track')
    for p in (ROOT/'tests/tucklet-integration').glob('*.py'): ast.parse(p.read_text())
    manifest=EVIDENCE/'assignment00610-artifacts.json'
    if manifest.exists():
        for row in json.loads(manifest.read_text()): assert sha(ROOT/row['path'])==row['sha256'],row['path']
        checks.append('All recorded assignment artifact hashes match')
    for check in checks: print('PASS',check)
    result=dict(verdict='PASS',scope='Automatic local Studio integration only',
        hostedPlayback='BLOCKED_NO_AUTHORIZED_PUBLISHED_ASSET',visualCapture='WORLD_BLANK',
        maxTransformError=max(errors),repeatedPhasePairs=len(repeats),maxRepeatedPhaseDelta=max(repeats),checks=checks)
    print(f'{len(checks)} checks passed. Hosted playback and full-game readiness remain unverified.')
    return result


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--output',type=Path)
    args=parser.parse_args()
    result=verify()
    if args.output: args.output.write_text(json.dumps(result,indent=2)+'\n')
