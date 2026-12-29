"""Render existing actions read-only. Never authors keys or saves a blend/FBX."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Vector

NAME = "NM001_Tucklet_Breathing_TR_0068_Candidate01"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, required=True)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    root = args.root.resolve()
    sys.path.insert(0, str(root/"blender/scripts"))
    from TuckletBreathingCandidate0068 import static_fingerprint, coordinates
    source = root/"blender/models/NM001_Tucklet_v003.blend"
    candidate = root/"blender/models/candidates"/(NAME+".blend")
    fbx = root/"blender/exports/candidates"/(NAME+".fbx")
    hashes = {p.relative_to(root).as_posix(): digest(p) for p in (source, candidate, fbx)}
    folder = root/"scratch/assignment0069-render-frames"
    folder.mkdir(exist_ok=True)
    records = {}
    for label, path, action_name in (("original", source, "NM001_Tucklet_Idle_v003"),
                                     ("candidate", candidate, NAME)):
        bpy.ops.wm.open_mainfile(filepath=str(path))
        scene = bpy.context.scene
        rig, = [o for o in scene.objects if o.type == "ARMATURE"]
        mesh, = [o for o in scene.objects if o.type == "MESH"]
        rig.animation_data.action = bpy.data.actions[action_name]
        for bone in rig.pose.bones:
            bone.matrix_basis = Matrix.Identity(4)
        scene.frame_set(1)
        bpy.context.view_layer.update()
        fingerprint = static_fingerprint(mesh, rig)
        scene.render.engine = "BLENDER_EEVEE"
        scene.eevee.taa_render_samples = 32
        scene.render.resolution_x = scene.render.resolution_y = 384
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = "PNG"
        camera = scene.camera
        front_camera = camera.matrix_world.copy()
        front_type, front_scale = camera.data.type, camera.data.ortho_scale
        # Fixed profile view in the measured rig coordinate system. The camera
        # changes only the view. No pose, vertex or image deformation is added.
        up = (rig.matrix_world.to_3x3() @ Vector((0,0,1))).normalized()
        back = (rig.matrix_world.to_3x3() @ Vector((1,0,0))).normalized()
        right = up.cross(back).normalized()
        neutral = coordinates(mesh, rig)
        center_local = Vector(((neutral.min(axis=0)+neutral.max(axis=0))/2).tolist())
        center = rig.matrix_world @ center_local
        side_camera = Matrix((right, up, back)).transposed().to_4x4()
        side_camera.translation = center+back*10
        records[label] = dict(path=path.relative_to(root).as_posix(), action=action_name,
                              fingerprint=fingerprint, frames=[],
                              rigWorldMatrix=[list(row) for row in rig.matrix_world],
                              frontCamera=[list(row) for row in front_camera],
                              sideCamera=[list(row) for row in side_camera])
        for view, matrix in (("front", front_camera), ("side", side_camera)):
            camera.matrix_world = matrix
            camera.data.type = front_type if view == "front" else "ORTHO"
            camera.data.ortho_scale = front_scale if view == "front" else 4.4
            for frame in range(1,97,2):
                scene.frame_set(frame)
                bpy.context.view_layer.update()
                scene.render.filepath = str(folder/f"{view}-{label}-{frame:03}.png")
                bpy.ops.render.render(write_still=True)
                if view == "front":
                    points = coordinates(mesh, rig)
                    records[label]["frames"].append(dict(frame=frame,time=(frame-1)/24,
                        rigDimensions=(points.max(axis=0)-points.min(axis=0)).tolist(),
                        minimum=points.min(axis=0).tolist(), maximum=points.max(axis=0).tolist()))
    assert records["original"]["fingerprint"] == records["candidate"]["fingerprint"]
    assert all(digest(root/p) == value for p,value in hashes.items())
    (root/"docs/evidence/assignment0069-render-audit.json").write_text(json.dumps(dict(
        blenderVersion=bpy.app.version_string, savedAssets=False, authoredKeys=False,
        hashesBefore=hashes, hashesAfter=hashes, renders=records),indent=2)+"\n")
    print("PASS read-only render of original and Candidate01, front and side, 48 frames per view")


if __name__ == "__main__":
    main()
