"""Read approved Blender and FBX animation data without saving either asset."""
import argparse
import json
from pathlib import Path
import sys

import bpy


def inventory():
    actions = []
    for action in bpy.data.actions:
        curves = list(getattr(action, "fcurves", []))
        for layer in getattr(action, "layers", []):
            for strip in layer.strips:
                for bag in getattr(strip, "channelbags", []):
                    curves.extend(bag.fcurves)
        unique = {curve.as_pointer(): curve for curve in curves}
        rows = []
        for curve in unique.values():
            points = [tuple(point.co) for point in curve.keyframe_points]
            values = [point[1] for point in points]
            rows.append(dict(path=curve.data_path, axis=curve.array_index, keys=len(points),
                             minimum=min(values) if values else None, maximum=max(values) if values else None))
        actions.append(dict(name=action.name, frameRange=list(action.frame_range), curves=rows))
    rigs = []
    for obj in bpy.data.objects:
        if obj.type != "ARMATURE":
            continue
        samples = []
        for frame in (1, 25, 49, 73, 97):
            bpy.context.scene.frame_set(frame)
            samples.append(dict(frame=frame, bones={bone.name: dict(scale=list(bone.scale),
                                location=list(bone.location), rotation=list(bone.rotation_quaternion))
                                for bone in obj.pose.bones}))
        rigs.append(dict(name=obj.name, bones=[bone.name for bone in obj.data.bones], samples=samples))
    return dict(actions=actions, rigs=rigs, meshes=[dict(name=obj.name,
                modifiers=[dict(type=mod.type, target=getattr(getattr(mod, "object", None), "name", None))
                           for mod in obj.modifiers], vertexGroups=[group.name for group in obj.vertex_groups])
                for obj in bpy.data.objects if obj.type == "MESH"])


parser = argparse.ArgumentParser()
parser.add_argument("--root", type=Path, required=True)
parser.add_argument("--output", type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
bpy.ops.wm.open_mainfile(filepath=str(args.root / "blender/models/NM001_Tucklet_v003.blend"))
source = inventory()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(args.root / "blender/exports/NM001_Tucklet_v003.fbx"))
export = inventory()
args.output.write_text(json.dumps(dict(blenderVersion=bpy.app.version_string, source=source, exportedFbx=export,
                      readOnly=True, savedAssets=False), indent=2), encoding="utf-8")
print("INSPECTED approved source and FBX without saving assets")
