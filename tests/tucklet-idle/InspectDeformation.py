"""Read-only Blender/FBX deformation audit. Never saves an approved asset."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

import bpy
import numpy as np


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def points(mesh):
    evaluated = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    data = evaluated.to_mesh()
    try:
        return np.array([list(evaluated.matrix_world @ vertex.co) for vertex in data.vertices])
    finally:
        evaluated.to_mesh_clear()


def inspect():
    rig, = [obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"]
    mesh, = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    action = rig.animation_data.action
    start, end = (int(value) for value in action.frame_range)
    assert end-start == 96, "Unexpected clip duration"
    group_names = {group.index: group.name for group in mesh.vertex_groups}
    puff_ids = [vertex.index for vertex in mesh.data.vertices
                if any(group_names[g.group] == "Puff" and g.weight > 0.999999
                       for g in vertex.groups)]
    hierarchy = [dict(name=bone.name, parent=bone.parent.name if bone.parent else None,
                      children=[child.name for child in bone.children], deform=bone.use_deform)
                 for bone in rig.data.bones]
    rows, vertices, first = [], {}, {}
    max_translation = {bone.name: 0.0 for bone in rig.pose.bones}
    max_rotation = dict(max_translation)
    for frame in range(start, end+1):
        bpy.context.scene.frame_set(frame)
        bpy.context.view_layer.update()
        bones = {}
        for bone in rig.pose.bones:
            # Parent-relative evaluated matrix includes inherited effects, not just F-curves.
            local = (bone.parent.matrix.inverted() @ bone.matrix
                     if bone.parent else bone.matrix.copy())
            location, rotation, scale = local.decompose()
            if bone.name not in first:
                first[bone.name] = (location.copy(), rotation.copy())
            origin, orientation = first[bone.name]
            max_translation[bone.name] = max(max_translation[bone.name], (location-origin).length)
            # Quaternion sign is irrelevant to orientation. Clamp float rounding at identity.
            current, initial = np.array(rotation, dtype=float), np.array(orientation, dtype=float)
            dot = min(1.0, abs(float(np.dot(current, initial) /
                                     (np.linalg.norm(current)*np.linalg.norm(initial)))))
            angle = 2 * np.arccos(dot)
            max_rotation[bone.name] = max(max_rotation[bone.name], float(angle))
            bones[bone.name] = dict(location=list(location), rotation=list(rotation), scale=list(scale))
        if frame-start in (0, 24, 48, 72, 96):
            rows.append(dict(frame=frame, bones=bones))
        vertices[frame] = points(mesh)
    rest = vertices[start]
    peak_frame = max(vertices, key=lambda frame: np.linalg.norm(vertices[frame]-rest, axis=1).max())
    peak = vertices[peak_frame]
    source, target = rest[puff_ids], peak[puff_ids]
    origin, destination = source.mean(axis=0), target.mean(axis=0)
    u, _, vt = np.linalg.svd((source-origin).T @ (target-destination))
    parity = np.eye(3)
    parity[2, 2] = np.linalg.det(u @ vt)
    rotation = u @ parity @ vt
    fitted = (source-origin) @ rotation + destination
    errors = np.linalg.norm(fitted-target, axis=1)
    rest_distances = np.linalg.norm(source[:, None, :] - source[None, :, :], axis=2)
    peak_distances = np.linalg.norm(target[:, None, :] - target[None, :, :], axis=2)
    a, b = np.unravel_index(np.abs(peak_distances-rest_distances).argmax(), rest_distances.shape)
    curves = list(getattr(action, "fcurves", []))
    for layer in getattr(action, "layers", []):
        for strip in layer.strips:
            for bag in getattr(strip, "channelbags", []):
                curves.extend(bag.fcurves)
    curves = {curve.as_pointer(): curve for curve in curves}.values()
    mesh.data.calc_loop_triangles()
    return dict(rig=rig.name, hierarchy=hierarchy, mesh=mesh.name,
                vertices=len(rest), polygons=len(mesh.data.polygons),
                triangles=len(mesh.data.loop_triangles),
                frameRange=[start, end], fps=bpy.context.scene.render.fps,
                action=action.name,
                curves=[dict(path=curve.data_path, axis=curve.array_index,
                             keys=[[float(v) for v in point.co] for point in curve.keyframe_points])
                        for curve in curves],
                evaluatedFrames=97, samples=rows, parentRelativeTranslationMaximum=max_translation,
                parentRelativeRotationMaximumRadians=max_rotation,
                meshPeakDisplacementMaximum=float(np.linalg.norm(peak-rest, axis=1).max()),
                meshPeakFrame=peak_frame,
                meshLoopClosureMaximum=float(np.linalg.norm(vertices[end]-rest, axis=1).max()),
                fullyPuffWeightedVertices=len(puff_ids),
                bestRigidFitOnFullyPuffWeightedVertices=dict(
                    rmsError=float(np.sqrt(np.mean(errors**2))), maximumError=float(errors.max())),
                rigidDistanceCounterexample=dict(
                    vertexIds=[puff_ids[int(a)], puff_ids[int(b)]],
                    weights=[dict(Puff=1), dict(Puff=1)],
                    restDistance=float(rest_distances[a, b]),
                    peakDistance=float(peak_distances[a, b]),
                    absoluteChange=float(abs(peak_distances[a, b]-rest_distances[a, b]))))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    root = args.root.resolve()
    blend = root / "blender/models/NM001_Tucklet_v003.blend"
    fbx = root / "blender/exports/NM001_Tucklet_v003.fbx"
    # Keep audit output away from approved source/asset directories.
    output = args.output.resolve()
    assert output.suffix == ".json" and (root / "docs/evidence") in output.parents
    before = {str(path.relative_to(root)): sha256(path) for path in (blend, fbx)}
    bpy.ops.wm.open_mainfile(filepath=str(blend))
    source = inspect()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(fbx))
    exported = inspect()
    after = {str(path.relative_to(root)): sha256(path) for path in (blend, fbx)}
    assert before == after, "Approved asset hash changed"
    result = dict(blenderVersion=bpy.app.version_string, source=source, exportedFbx=exported,
                  sourceHashesBefore=before, sourceHashesAfter=after, savedAssets=False)
    output.write_text(json.dumps(result, indent=2)+"\n", encoding="utf-8")
    for name in ("source", "exportedFbx"):
        item = result[name]
        print(name, json.dumps({key: item[key] for key in (
            "hierarchy", "parentRelativeTranslationMaximum", "parentRelativeRotationMaximumRadians",
            "meshPeakDisplacementMaximum", "meshLoopClosureMaximum", "fullyPuffWeightedVertices",
            "bestRigidFitOnFullyPuffWeightedVertices", "rigidDistanceCounterexample")}))
    print("READ_ONLY_ASSET_HASH_CHECK PASS")


if __name__ == "__main__":
    main()
