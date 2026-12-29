"""Fresh read-only inspection of the two existing FBX exports."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

import bpy

NAME='NM001_Tucklet_Breathing_TR_0068_Candidate01'


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--root',type=Path,required=True)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    root=args.root.resolve()
    sys.path.insert(0,str(root/'tests/tucklet-idle'))
    from InspectDeformation import inspect
    paths={'original':root/'blender/exports/NM001_Tucklet_v003.fbx',
           'candidate':root/f'blender/exports/candidates/{NAME}.fbx'}
    sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest().upper()
    before={key:sha(path) for key,path in paths.items()}
    results={}
    for label,path in paths.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.fbx(filepath=str(path))
        item=inspect()
        assert item['vertices']==1296 and item['triangles']==2572
        assert item['meshLoopClosureMaximum']==0
        assert item['frameRange'][1]-item['frameRange'][0]==96
        assert {row['name'] for row in item['hierarchy']}=={'Root','Puff','Corner_L','Corner_R','Carry'}
        if label=='candidate':
            assert item['parentRelativeTranslationMaximum']['Puff']>0.06
            assert item['parentRelativeRotationMaximumRadians']['Puff']>0.006
            assert all(abs(scale-1)<2e-6 for row in item['samples']
                       for bone in row['bones'].values() for scale in bone['scale'])
        results[label]=dict(path=path.relative_to(root).as_posix(),inspection=item)
    after={key:sha(path) for key,path in paths.items()}
    assert before==after
    output=root/'docs/evidence/assignment0069-export-inspection.json'
    output.write_text(json.dumps(dict(blenderVersion=bpy.app.version_string,
        hashesBefore=before,hashesAfter=after,savedAssets=False,exports=results),indent=2)+'\n')
    print('PASS both existing FBX exports inspected read-only, exact mesh loop closure and preserved file hashes')


if __name__=='__main__':
    main()
