"""Author an isolated rigid-motion fit of the approved scale breath. No uploads."""
import argparse
import hashlib
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

import bpy
from mathutils import Matrix
import numpy as np


NAME = "NM001_Tucklet_Breathing_TR_0068_Candidate01"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def coordinates(mesh, rig):
    evaluated = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    data = evaluated.to_mesh()
    transform = rig.matrix_world.inverted() @ evaluated.matrix_world
    try:
        return np.array([list(transform @ vertex.co) for vertex in data.vertices])
    finally:
        evaluated.to_mesh_clear()


def static_fingerprint(mesh, rig):
    data = dict(vertices=[list(vertex.co) for vertex in mesh.data.vertices],
                polygons=[list(face.vertices) for face in mesh.data.polygons],
                weights=[[(g.group, g.weight) for g in vertex.groups] for vertex in mesh.data.vertices],
                groups=[group.name for group in mesh.vertex_groups],
                uv=[list(loop.uv) for loop in mesh.data.uv_layers.active.data],
                bones=[dict(name=bone.name, parent=bone.parent.name if bone.parent else None,
                            deform=bone.use_deform, matrix=[list(row) for row in bone.matrix_local])
                       for bone in rig.data.bones])
    return hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest().upper()


def rigid_fit(source, target, weights):
    weights = weights / weights.sum()
    first = (weights[:, None]*source).sum(axis=0)
    second = (weights[:, None]*target).sum(axis=0)
    u, _, vt = np.linalg.svd((source-first).T @ (weights[:, None]*(target-second)))
    parity = np.eye(3)
    parity[2, 2] = np.linalg.det(u @ vt)
    rotation = (u @ parity @ vt).T
    result = np.eye(4)
    result[:3, :3] = rotation
    result[:3, 3] = second-rotation@first
    return result


def cf(matrix):
    return [float(x) for x in matrix[:3, 3]] + [float(x) for x in matrix[:3, :3].flatten()]


def from_cf(value):
    matrix = np.eye(4)
    matrix[:3, 3] = value[:3]
    matrix[:3, :3] = np.array(value[3:]).reshape(3, 3)
    return matrix


def add_property(parent, kind, name, value):
    ET.SubElement(parent, kind, name=name).text = str(value)


def write_sequence(path, frames, model_scale):
    document = ET.Element("roblox", version="4")
    sequence = ET.SubElement(document, "Item", {"class": "KeyframeSequence", "referent": "SEQ0068"})
    properties = ET.SubElement(sequence, "Properties")
    add_property(properties, "string", "Name", NAME)
    add_property(properties, "bool", "Loop", "true")
    add_property(properties, "token", "Priority", 0)
    for index, frame in enumerate(frames):
        keyframe = ET.SubElement(sequence, "Item", {"class": "Keyframe", "referent": f"F{index}"})
        props = ET.SubElement(keyframe, "Properties")
        add_property(props, "string", "Name", f"Frame_{index:03}")
        add_property(props, "float", "Time", frame["time"])
        root = None
        for bone, value in frame["poses"].items():
            value = [v/model_scale if i < 3 else v for i, v in enumerate(value)]
            pose = ET.SubElement(keyframe if bone == "Root" else root, "Item",
                                 {"class": "Pose", "referent": f"P{index}_{bone}"})
            if bone == "Root":
                root = pose
            props = ET.SubElement(pose, "Properties")
            add_property(props, "string", "Name", bone)
            add_property(props, "float", "Weight", 1)
            add_property(props, "token", "EasingStyle", 0)
            add_property(props, "token", "EasingDirection", 0)
            transform = ET.SubElement(props, "CoordinateFrame", name="CFrame")
            for field, number in zip(("X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"), value):
                ET.SubElement(transform, field).text = repr(number)
    ET.indent(document)
    ET.ElementTree(document).write(path, encoding="utf-8", xml_declaration=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    root = args.root.resolve()
    source = root / "blender/models/NM001_Tucklet_v003.blend"
    before = digest(source)
    folder = root / "assets/animations" / NAME
    blend = root / "blender/models/candidates" / (NAME+".blend")
    fbx = root / "blender/exports/candidates" / (NAME+".fbx")
    for output in (folder, blend, fbx):
        assert not output.exists(), f"Candidate already exists. Preserve it before authoring a new candidate: {output}"
    for output in (folder, blend.parent, fbx.parent):
        output.mkdir(parents=True, exist_ok=True)
    binding = json.loads((root / "docs/evidence/assignment0068-binding.json").read_text())
    bpy.ops.wm.open_mainfile(filepath=str(source))
    scene = bpy.context.scene
    rig, = [obj for obj in scene.objects if obj.type == "ARMATURE"]
    mesh, = [obj for obj in scene.objects if obj.type == "MESH"]
    original = rig.animation_data.action
    original.use_fake_user = True
    original_fingerprint = static_fingerprint(mesh, rig)
    group = mesh.vertex_groups["Puff"].index
    weights = np.array([sum(g.weight for g in vertex.groups if g.group == group) for vertex in mesh.data.vertices])
    influenced = weights > 1e-5
    scene.frame_set(1)
    neutral = coordinates(mesh, rig)
    targets, matrices, source_scales = {}, {}, {}
    for frame in range(1, 98):
        scene.frame_set(frame)
        target = coordinates(mesh, rig)
        targets[frame] = target
        source_scales[frame] = list(rig.pose.bones["Puff"].scale)
        # Root and all other influences remain fixed. Undo Puff's blend weight,
        # then solve the original full-mesh least-squares objective with w^2.
        unblended = neutral[influenced] + (target[influenced]-neutral[influenced])/weights[influenced, None]
        matrices[frame] = (np.eye(4) if frame in (1, 97) else
                           rigid_fit(neutral[influenced], unblended, weights[influenced]**2))
    candidate = bpy.data.actions.new(NAME)
    candidate.use_fake_user = True
    rig.animation_data.action = candidate
    bind = np.array(rig.data.bones["Puff"].matrix_local)
    # Derived from the approved rig heads and measured Studio heads. This is
    # a proper rotation, mapping Blender (x,y,z) to Studio (-x,z,y).
    axes = np.array([[-1,0,0,0], [0,0,1,0], [0,1,0,0], [0,0,0,1]], dtype=float)
    studio_bind = from_cf(binding["Bones"]["Puff"]["CFrame"])
    for bone in rig.data.bones:
        if bone.parent:
            head = axes[:3, :3] @ np.array(bone.head_local)
            assert np.max(np.abs(head-np.array(binding["Bones"][bone.name]["CFrame"][:3]))) < 1e-5
    frames, errors, dimensions = [], [], []
    previous = None
    for frame in range(1, 98):
        scene.frame_set(frame)
        for bone in rig.pose.bones:
            bone.matrix_basis = Matrix.Identity(4)
        puff = rig.pose.bones["Puff"]
        puff.rotation_mode = "QUATERNION"
        puff.matrix_basis = Matrix((np.linalg.inv(bind) @ matrices[frame] @ bind).tolist())
        puff.scale = (1, 1, 1)
        if previous is not None and puff.rotation_quaternion.dot(previous) < 0:
            puff.rotation_quaternion.negate()
        previous = puff.rotation_quaternion.copy()
        puff.keyframe_insert("location", frame=frame)
        puff.keyframe_insert("rotation_quaternion", frame=frame)
        bpy.context.view_layer.update()
        posed = coordinates(mesh, rig)
        residual = np.linalg.norm(posed-targets[frame], axis=1)
        errors.append(dict(frame=frame, rms=float(np.sqrt(np.mean(residual**2))), maximum=float(residual.max())))
        dimensions.append(dict(frame=frame, source=(targets[frame].max(axis=0)-targets[frame].min(axis=0)).tolist(),
                               candidate=(posed.max(axis=0)-posed.min(axis=0)).tolist(),
                               bottom=float(posed[:, 2].min())))
        studio_delta = axes @ matrices[frame] @ axes.T
        poses = {name: cf(np.eye(4)) for name in ("Root", "Puff", "Corner_L", "Corner_R", "Carry")}
        poses["Puff"] = cf(np.linalg.inv(studio_bind) @ studio_delta @ studio_bind)
        frames.append(dict(frame=frame, time=(frame-1)/24, sourceScale=source_scales[frame], poses=poses,
                           blenderRigDelta=cf(matrices[frame])))
    for layer in candidate.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                for curve in bag.fcurves:
                    for point in curve.keyframe_points:
                        point.interpolation = "LINEAR"
    assert static_fingerprint(mesh, rig) == original_fingerprint
    scene.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=str(blend), check_existing=False)
    bpy.ops.object.select_all(action="DESELECT")
    mesh.select_set(True)
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.fbx(filepath=str(fbx), use_selection=True, object_types={"MESH", "ARMATURE"},
                             add_leaf_bones=False, bake_anim=True, bake_anim_use_all_actions=False,
                             bake_anim_use_nla_strips=False, bake_anim_simplify_factor=0,
                             bake_anim_step=1, axis_forward="-Z", axis_up="Y")
    assert digest(source) == before
    sequence = folder / (NAME+".rbxmx")
    write_sequence(sequence, frames, binding["ModelScale"])
    payload = dict(name=NAME, approval="REQUIRES_USER_REVIEW_NOT_PRODUCTION", fps=24, duration=4,
                   sourceAction=original.name, sourceSha256=before, algorithm="Puff weighted rigid least-squares fit, Root fixed",
                   intendedMovingBones=["Puff"], fixedBones=["Root", "Corner_L", "Corner_R", "Carry"],
                   coordinateMapping="Blender rig (x,y,z) to Studio Root (-x,z,y)",
                   targetModelScale=binding["ModelScale"],
                   poseUnits="Desired actual Bone.Transform offsets. Divide translations by targetModelScale when encoding a clip.",
                   staticFingerprintOriginal=original_fingerprint, staticFingerprintCandidate=static_fingerprint(mesh, rig),
                   frames=frames, errors=errors, dimensions=dimensions)
    (folder / (NAME+".json")).write_text(json.dumps(payload, indent=2)+"\n", encoding="utf-8")
    if args.render:
        scene.render.engine = "BLENDER_EEVEE"
        scene.render.resolution_x = scene.render.resolution_y = 512
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = "PNG"
        for label, action in (("original", original), ("candidate", candidate)):
            rig.animation_data.action = action
            for frame in (1, 25, 49, 73, 97):
                if label == "original":
                    for bone in rig.pose.bones:
                        bone.matrix_basis = Matrix.Identity(4)
                scene.frame_set(frame)
                bpy.context.view_layer.update()
                scene.render.filepath = str(root / "docs/evidence" / f"assignment0068-{label}-{frame:03}.png")
                bpy.ops.render.render(write_still=True)
    print("CANDIDATE_AUTHORED", NAME)
    print("STATIC_GEOMETRY_RIG_UV_WEIGHTS_PRESERVED", original_fingerprint)
    print("PEAK_FIT_ERROR", errors[48])
    print("PEAK_DIMENSIONS", dimensions[48])


if __name__ == "__main__":
    main()
