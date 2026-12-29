"""Read approved Blender/FBX inputs in memory without modifying or exporting them.

Run with Blender background --python this-file -- repository-root output-json.
"""
import bpy
import hashlib
import json
from pathlib import Path
import sys

root, output = map(Path, sys.argv[sys.argv.index('--') + 1:])
result = []
for relative in (
    'blender/models/NM001_Tucklet_v003.blend',
    'blender/models/Nightmare_Egg_v001.blend',
    'blender/exports/NM001_Tucklet_v003.fbx',
    'blender/exports/Nightmare_Egg_v001.fbx',
):
    path = root / relative
    before = hashlib.sha256(path.read_bytes()).hexdigest().upper()
    if path.suffix == '.blend':
        bpy.ops.wm.open_mainfile(filepath=str(path))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.fbx(filepath=str(path))
    meshes = []
    for obj in bpy.data.objects:
        if obj.type != 'MESH':
            continue
        obj.data.calc_loop_triangles()
        meshes.append(dict(name=obj.name, dimensions=list(obj.dimensions),
                           vertices=len(obj.data.vertices), triangles=len(obj.data.loop_triangles),
                           uvLayers=[uv.name for uv in obj.data.uv_layers],
                           vertexGroups=[g.name for g in obj.vertex_groups]))
    result.append(dict(path=relative, sha256=before, meshes=meshes,
                       armatures=[dict(name=obj.name, bones=[b.name for b in obj.data.bones])
                                  for obj in bpy.data.objects if obj.type == 'ARMATURE'],
                       actions=[dict(name=a.name, frameRange=list(a.frame_range)) for a in bpy.data.actions],
                       images=[dict(name=i.name, path=i.filepath, width=i.size[0], height=i.size[1],
                                    packed=i.packed_file is not None)
                               for i in bpy.data.images if i.source == 'FILE'],
                       fps=bpy.context.scene.render.fps,
                       preserved=hashlib.sha256(path.read_bytes()).hexdigest().upper() == before))
output.write_text(json.dumps(result, indent=2), encoding='utf-8')
assert all(r['preserved'] for r in result)
