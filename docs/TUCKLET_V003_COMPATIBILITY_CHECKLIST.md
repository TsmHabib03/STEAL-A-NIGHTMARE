# Tucklet v003 compatibility correction checklist

**Status · Investigation and recommendations · No source asset or gameplay changes · 2026-12-28**

## Verified baseline

- Source files are `blender/models/NM001_Tucklet_v003.blend`, `blender/exports/NM001_Tucklet_v003.fbx`, `assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png`, and `blender/scripts/NM001_Tucklet_v003.py`.
- Blender source uses metric units with unit scale 1.0. Mesh extents are X 4.980, Y 3.4068, Z 3.010 units. The approved Roblox dimensions are width 4.98, height 3.01, depth 3.41 studs.
- Source scene has one skinned mesh, four deform bones (`Root`, `Puff`, `Corner_L`, `Corner_R`), a non-deforming `Carry` bone, and action `NM001_Tucklet_Idle_v003` at 24 fps over frames 1–97.
- The imported isolated Studio instance contained one MeshPart, an AnimationController and the four deform bones. It had no `Carry` Bone or Roblox `Animation` object. Its TextureID failed to resolve in Output.
- The source generator creates/saves Blender source and refuses to overwrite v003 outputs. Its source does not show an FBX export call. The delivered FBX was separately produced and has a relative texture path to `NM001_Tucklet_v003.fbm/NM001_Tucklet_v003.png`, which was missing beside the original export.
- The isolated model was locally adjusted to scale 0.01 relative to its imported scale and measured 4.980 × 3.010 × 3.407 studs. This correction was in the test place only. It is not an update to the FBX or production display.

## Texture correction checklist

1. Confirm the atlas opens as a valid 512 × 512 RGB PNG and compare its UV layout with the mesh's `Cotton` UV layer. Blender source currently points to the atlas and packs an image copy.
2. On a new export copy, either embed the texture in FBX using Blender's path mode `COPY` with embedding enabled, or provide the image as an explicit neighboring FBX sidecar at the exact relative path `NM001_Tucklet_v003.fbm/NM001_Tucklet_v003.png`. Keep the original files untouched.
3. Re-import in a clean isolated Studio test and check both `MeshPart.TextureID` and any `SurfaceAppearance.ColorMap`. A non-empty ID is insufficient. Confirm no missing content warning and compare the visible stitch pattern to the PNG.
4. If Studio's native importer generates a reference that still cannot resolve, the image must be available as a Roblox Image asset in the appropriate creator context. Upload only through an authorized route with asset:write and asset:read permission and user-approved asset creation. Record the returned ID and moderation state. Never fabricate an ID.
5. Test in Play after import so a transient viewport preview is not mistaken for a durable available texture.

**Likely cause:** the FBX points to a non-present sidecar, and the imported TextureID's content is not available to the current place/session. The earlier import's exact path cannot be established, so the missing sidecar is a concrete portability defect while the unresolved asset reference is the observed Studio failure. A new sidecar or embedded export alone may not solve Roblox runtime delivery if the image has no accessible Roblox asset representation.

## Carry marker and rig correction checklist

1. Inspect the exported FBX skeleton tree, not just Blender's armature. Confirm `Carry` is included, parented to `Root`, with its intended transform, and that mesh vertex groups remain the four deformation groups.
2. The source marks `Carry.use_deform = False`. This is a likely reason an exporter/importer omitted it. Test on a duplicate source scene whether exporting a non-deforming/helper bone retains it. Do not add weights to the Carry marker or change the original source.
3. If the exporter or Roblox importer strips non-deforming bones, preserve the marker as a supported helper/joint in a separately versioned export copy, or add a named `Attachment` to the imported model using the measured Carry transform. Confirm world transform and avatar clearance. Do not claim the original marker survived if it was reconstructed as an Attachment.
4. Keep the articulated bones under a single root, avoid unsupported constraints, and verify that animation changes only `Puff` scale as intended.
5. Check the imported rig in Studio for Bone count, parent chain, bind pose, pivot, skinned deformation, and no mesh drift. Run a clean Edit then Play check.

## Animation correction checklist

An FBX animation take does not necessarily become a Roblox `Animation` instance when the mesh is imported. Studio normally treats animation import as a separate animation asset/import action, and a playable Roblox `Animation` needs an accessible Roblox animation asset ID.

1. In a duplicate Blender scene/export, make `NM001_Tucklet_Idle_v003` the active action, set frame range 1–97 at 24 fps, enable animation/bake action export, disable all-actions and NLA-strip export unless deliberately needed, and preserve the armature and mesh skeleton in the same coordinate system.
2. Export mesh/armature and animation in a supported FBX workflow. Verify the FBX contains the animation take and keyed `Puff` bone transform by re-importing into a fresh Blender scene and inspecting the action and midpoint deformation.
3. Import/upload the animation through the appropriate Roblox Studio animation workflow. This may require an authorized owner/group context and a separately approved animation asset upload. Do not use an ID until the operation succeeds and permissions allow it.
4. Add an `Animation` instance with the verified ID to a disposable test copy, load it through the imported `AnimationController`'s `Animator`, and observe at least one full four-second loop. Check repeat, scale deformation, root stability and Output.

## Recommended export profile for a new version

Do not regenerate over v003. Create a new versioned working copy and output names. Recommended Blender FBX export checks are selected mesh plus armature only, apply transform consistently, `-Z Forward` and `Y Up`, apply unit conversion deliberately, mesh smoothing enabled, triangulation consistent with the audited 2,572 triangles, leaf bones disabled, armature deform bones enabled, animation enabled with active action baked, NLA/all-actions disabled unless used, and texture embedded or copied to an exact sidecar path. Preserve meaningful object, material, armature and bone names. Re-import the FBX in Blender and compare mesh extents, triangle count, UVs, material image path, bone hierarchy and action before Studio import.

The original FBX showed a 28× oversized linear scale on import. The approved dimensions prove the correct import multiplier for this particular file is `0.01` relative to that imported instance. Do not infer that all Studio FBX imports need 1/28. For each candidate export, measure the imported MeshPart's `Size` in world orientation, compare axis-mapped dimensions to 4.98 × 3.01 × 3.41, and calculate `factor = targetHeight / importedWorldHeight`. Apply one uniform factor to preserve proportions, then check width and depth. Ground the world-space mesh bounds on the target support surface and verify front direction against the source face. Record import settings and measured values.

## Acceptance evidence required

- New-version source/export hashes and no original-file overwrite.
- Texture ID or ColorMap resolves in Edit and Play with no Output content error.
- Imported dimensions match the three approved dimensions within a chosen tolerance of ±0.02 studs.
- World-space bottom rests on the support plane within ±0.02 studs and front is correct.
- Four deformation bones and Carry marker or its explicitly documented equivalent have verified transforms.
- Idle animation plays and loops for at least two full cycles without drift or errors.
- Pedestal fit, non-collision, and carry placement/clearance are checked in an isolated place.
- Screenshot evidence from actual Studio, plus a separately recorded cloud upload/moderation state if assets were uploaded.

No export was changed, no asset was uploaded, and no Roblox rig/animation or texture acceptance is claimed by this checklist.
