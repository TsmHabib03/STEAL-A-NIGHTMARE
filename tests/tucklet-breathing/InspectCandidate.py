"""Read-only candidate/FBX audit and optional actual scene-frame rendering."""
import argparse
import json
from pathlib import Path
import sys

import bpy
from mathutils import Matrix


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    root = args.root.resolve()
    sys.path.insert(0, str(root / "blender/scripts"))
    sys.path.insert(0, str(root / "tests/tucklet-idle"))
    from TuckletBreathingCandidate0068 import NAME, digest, static_fingerprint
    from InspectDeformation import inspect
    source = root / "blender/models/NM001_Tucklet_v003.blend"
    blend = root / "blender/models/candidates" / (NAME+".blend")
    fbx = root / "blender/exports/candidates" / (NAME+".fbx")
    hashes = {str(p.relative_to(root)): digest(p) for p in (source, blend, fbx)}
    bpy.ops.wm.open_mainfile(filepath=str(source))
    rig, = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    mesh, = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    original_fingerprint = static_fingerprint(mesh, rig)
    bpy.ops.wm.open_mainfile(filepath=str(blend))
    scene = bpy.context.scene
    rig, = [o for o in scene.objects if o.type == "ARMATURE"]
    mesh, = [o for o in scene.objects if o.type == "MESH"]
    candidate_fingerprint = static_fingerprint(mesh, rig)
    assert original_fingerprint == candidate_fingerprint
    candidate = bpy.data.actions[NAME]
    original = bpy.data.actions["NM001_Tucklet_Idle_v003"]
    rig.animation_data.action = candidate
    authored = inspect()
    if args.render:
        scene.render.engine = "BLENDER_EEVEE"
        scene.render.resolution_x = scene.render.resolution_y = 384
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = "PNG"
        scene.eevee.taa_render_samples = 16
        folder = root / "scratch/assignment0068-review-frames"
        folder.mkdir(exist_ok=True)
        for label, action in (("original", original), ("candidate", candidate)):
            rig.animation_data.action = action
            for bone in rig.pose.bones:
                bone.matrix_basis = Matrix.Identity(4)
            for frame in range(1, 97, 2):
                scene.frame_set(frame)
                bpy.context.view_layer.update()
                scene.render.filepath = str(folder / f"{label}-{frame:03}.png")
                bpy.ops.render.render(write_still=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(fbx))
    exported = inspect()
    assert all(digest(root / p) == h for p, h in hashes.items())
    result = dict(blenderVersion=bpy.app.version_string, authored=authored, exportedFbx=exported,
                  originalFingerprint=original_fingerprint, candidateFingerprint=candidate_fingerprint,
                  hashesBefore=hashes, hashesAfter=hashes, savedAssets=False)
    (root / "docs/evidence/assignment0068-export-audit.json").write_text(
        json.dumps(result, indent=2)+"\n", encoding="utf-8")
    for label, item in (("authored", authored), ("FBX", exported)):
        print(label, item["frameRange"], item["parentRelativeTranslationMaximum"],
              item["parentRelativeRotationMaximumRadians"], item["meshLoopClosureMaximum"])
    print("READ_ONLY_CANDIDATE_AUDIT PASS")


if __name__ == "__main__":
    main()
