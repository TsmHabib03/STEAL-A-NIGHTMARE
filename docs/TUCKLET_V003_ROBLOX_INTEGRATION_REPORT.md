# Tucklet v003 Roblox integration report

**Assignment 001 · Blender audit complete · Local Studio import and mesh inspection completed · texture and animation validation incomplete · 2026-12-28**

## Summary

The delivered Blender scene, FBX, atlas, generator, action and three preview renders are present and readable. Studio's native Import 3D workflow is now available in the isolated `STEAL-A-NIGHTMARE-Tucklet-v003-Test.rbxl` place, and an imported Tucklet mesh is visible in the actual Edit viewport. Its texture reference fails to resolve. The imported geometry was locally scaled and positioned for inspection. Rig playback and cloud upload are still unverified.

The isolated test place is open in Studio Edit mode. The existing 003.1A snapshot remains intact. The test place already contains the six-plot graybox. The imported model is at `Workspace.NM001_Tucklet_v003`, placed outside the courtyard at approximately X=130. No production display was replaced and no place snapshot was saved over.

## Asset inventory

| Deliverable | Path | Bytes | Audit result |
| --- | --- | ---: | --- |
| Blender source | `blender/models/NM001_Tucklet_v003.blend` | 680,257 | Opened read-only in Blender 5.3.1. Scene `NM001_Tucklet_v003` contains the named mesh and armature, plus three lights and a camera. |
| FBX export | `blender/exports/NM001_Tucklet_v003.fbx` | 379,004 | Binary FBX 7.4.0. Header and object records present. Export references absent `.fbm` sidecar. |
| Atlas | `assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png` | 256,218 | PNG, 512 × 512 RGB, nonblank. Blender scene material points to this file. |
| Generator | `blender/scripts/NM001_Tucklet_v003.py` | 7,786 | Present. Script refuses to overwrite existing v003 outputs. Not run during this audit. |
| Front preview | `assets/monsters/NM001_Tucklet_v003/Front.png` | 453,715 | Present, nonzero. |
| Portrait preview | `assets/monsters/NM001_Tucklet_v003/Portrait.png` | 485,032 | Present, nonzero. |
| Viewport preview | `assets/monsters/NM001_Tucklet_v003/Viewport.png` | 381,218 | Present, nonzero. |
| Production report | `docs/ASSET_PRODUCTION_LOG.md` | 3,014 | Present. Records the v003 geometry, rig, action and export options. |

Hashes were recorded during audit for every inventory item. The project already contains separate v001 and v002 atlas trials. They were not treated as v003 deliverables or edited.

## Blender scene facts

- Mesh dimensions are X 4.980, Y 3.4068 and Z 3.010 Blender units. The mesh has 1,296 vertices, 1,178 polygons and 2,572 evaluated triangles. The FBX includes mesh and armature nodes.
- The mesh has one `Cotton` UV layer and a single `Quilt | dusk cotton` material. Its image node uses the delivered v003 atlas. The image is packed in the Blender scene as well.
- The armature has `Root`, `Puff`, `Corner_L`, `Corner_R` and `Carry`. The four mesh vertex groups match the deform bones. `Carry` is explicitly non-deforming.
- Action `NM001_Tucklet_Idle_v003` spans frames 1–97 at 24 fps, which is 4 seconds inclusive by the authored timing convention. The motion animates `Puff` scale.
- Source mesh ground root is Z=0. The source front faces local -Y and the scene is Z-up.
- The source report describes five closed overlapping shells, manifold edges and normalized weights. Blender scene inspection confirms one mesh object, but did not independently rerun manifold or weight-sum tests.

## Compatibility assessment before import

| Area | Evidence and risk | Status |
| --- | --- | --- |
| Orientation | Blender source is Z-up and faces -Y. Exporter was configured with `-Z Forward, Y Up`. The binary FBX axis properties were not conclusively decoded in this audit. Roblox front should be checked against the asymmetrical face/button features after import. | Unverified in Roblox. |
| Scale | Source dimensions are 4.98 × 3.4068 × 3.01 Blender units. Under the import skill’s approximate 0.28 m/stud guidance, expected size is about 17.79 × 12.17 × 10.75 studs if units are interpreted as meters. This is a large creature relative to the report’s intended 4.98 × 3.41 × 3.01 stud dimensions. The source scene stores unit scale 1.0, so automatic FBX conversion may yield a different result. Do not scale production placements until actual Studio bounds are measured. | Material scale risk. |
| Texture | Blender scene material resolves to the delivered PNG. FBX contains a relative reference to `NM001_Tucklet_v003.fbm\NM001_Tucklet_v003.png`, but that sidecar directory/file is absent. A preview import may therefore lose texture unless the importer finds the source atlas or it is relinked. Original files were preserved. | Known portability issue. |
| Rig | One skinned mesh and five armature bones are in the source scene. The Carry bone is non-deforming and may be omitted or altered by FBX import. Roblox character animation normally requires a Roblox-supported rig and an uploaded animation asset. No animation asset ID is present. | Studio rig and playback tests blocked. |
| Pivot and ground | Mesh root is at source Z=0, but import pivot behavior and any retained armature transform are unknown. Need compare the imported bounding-box bottom and pivot, then place the model on a test pedestal. | Studio test blocked. |
| Collision | Mesh collision hull and collision fidelity have not been measured. Intended pedestal use should generally be non-colliding, with separate simple interaction geometry if required. | Not configured in Roblox. |
| Rendering cost | 2,572 triangles in one source mesh is modest as a single display, but is 72 above the report’s suggested starting target. Six simultaneous copies would be 15,432 source triangles before importer changes. Texture is 512². No low-end device capture or memory/performance measurement was run. | Needs device profiling. |

## Studio test environment and permission blocker

The existing 003.1A snapshot was copied to `STEAL-A-NIGHTMARE-Tucklet-v003-Test.rbxl` and opened in a separate Studio process. The copy initially matched the snapshot byte-for-byte. Existing snapshots were not overwritten. This test file is currently an unmodified disposable copy of the snapshot.

The documented Roblox MCP import procedure requires uploading the FBX as a Roblox Model. Because the FBX texture sidecar is missing, reliable texture verification may also require uploading the atlas as an Image. The user approved those uploads for this test. However, the connected Studio place is a local unpublished place with `PlaceId=0` and `GameId=0`. Roblox MCP returned `PLACE_NOT_PUBLISHED` for the permission check and for the request to enable the required `asset:write` and `asset:read` scopes. The import workflow does not provide a local-file-only insertion path. No upload was attempted and no permanent Roblox assets were created.

The isolated Studio copy was opened by the local Roblox Studio application. A duplicate-open attempt produced an explicit file-lock/read-only warning. Studio MCP did not expose local file import controls, and the native Studio UI could not be reliably inspected or controlled during this run. A local import through Studio Import 3D therefore was not completed. No production display, gameplay script, Rojo mapping, source Blender file, FBX or original saved place was changed. Since no imported model exists in Studio, Output errors, appearance, orientation, scale, texture rendering, animation playback, pedestal fit, carry clearance and Studio collision behavior have not been tested.

## Required follow-up before integration approval

1. Provide an experience-scoped Studio permission context for `asset:write` and `asset:read`, or authorize use of another appropriate test experience. Uploading the Model and, if needed, Image creates persistent assets under the connected creator account.
2. Re-export with the atlas embedded or place the matching atlas in a deliberate FBX sidecar location on a temporary export copy. Keep the original FBX untouched and compare the new export to this audit.
3. Import only into the isolated test place. Record actual MeshPart count, dimensions, front direction, texture IDs, surface appearance, pivot/bottom offset, collision settings and Output results.
4. Test the imported idle through a Roblox-compatible rig and animation asset. The Blender action alone is not proof that Studio can play it.
5. Place a non-colliding copy on an isolated pedestal, verify the Carry marker and avatar clearance, then capture a close-up and a low-end/mobile view. Do not replace production creature displays until those checks pass.

## Evidence and files changed

The source audit used Blender 5.3.1 background scene inspection, PNG metadata/pixel checks, binary FBX header and texture-reference inspection, and the asset production report. A screenshot of a Roblox import was not captured because no import occurred.

Files created for this assignment:

- `docs/TUCKLET_V003_ROBLOX_INTEGRATION_REPORT.md`
- `STEAL-A-NIGHTMARE-Tucklet-v003-Test.rbxl`, an isolated copy of the existing `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` snapshot.\n- `STEAL-A-NIGHTMARE-Tucklet-v003-LocalImport-Test.rbxl`, a second candidate copy prepared after Studio reported the first copy was already open/read-only.

No production files or pre-existing `.rbxl` snapshots were modified. Git changes remain uncommitted and no push or publish was performed.


## Recovery attempt update

The follow-up attempt confirmed that an available Studio file-open call can open the disposable .rbxl copy but cannot import an FBX from a local path. The documented Roblox skill specifies upload-and-insert through Open Cloud, and insert_asset accepts a Roblox asset ID rather than a local filename. The local Studio interface was observed through the computer-use session, but its state did not provide a usable importer flow and showed the duplicate-file lock warning. No FBX or atlas upload occurred, no place save occurred, and no Roblox validation is claimed. Both disposable copies remain local and the newest copy is prepared for a future manual Import 3D attempt in Studio if needed.

## Resume attempt · actual Studio observations

This section supersedes earlier statements above that no model was present or that the local Import 3D interface was unavailable. On reconnection, Studio reported the isolated place `STEAL-A-NIGHTMARE-Tucklet-v003-Test.rbxl` in Edit mode. The native Asset Importer / Import Queue panel was available. Its queue displayed an FBX row for `NM001_Tucklet_v003` with Creator `Me`, preset `Studio Default`, and a green status indicator. The row was not deliberately started during this attempt. A matching model was already present in `Workspace` before edits in this resume attempt. The exact operation that inserted it is not established, so this report does not attribute the insertion to the current attempt.

### Result classification

| Area | Classification | Evidence and result |
| --- | --- | --- |
| Blender source | Blender-verified | Previous audit facts above. Original `.blend`, original FBX and atlas were not modified. |
| Studio local model | Locally present and Studio-verified | `Workspace.NM001_Tucklet_v003` contained one skinned `MeshPart`, an `AnimationController`, and bones `Root`, `Puff`, `Corner_L`, `Corner_R`. Model and mesh were visible in Edit viewport. |
| Appearance and orientation | Partially Studio-verified | Viewport showed the upright quilted Tucklet silhouette and face. The imported source orientation had X rotation 90 degrees. Front asymmetry was visible, but no full axis-by-axis comparison against the source was performed. |
| Texture | Failed in current place | `TextureID` was nonempty (`rbxassetid://79215966906907`), but Studio Output reported `ContentId ... failed due to: No asset content representation found while do_not_fallback_to_baseline is set to true.` The currently rendered screenshot therefore shows the mesh appearance with unresolved atlas content, not a passing texture test. |
| Scale | Studio-verified after corrected local scale | Initial MeshPart bounds were approximately `498 × 301 × 340.679` studs. The user-approved target is `4.98 × 3.01 × 3.41` studs. Source Blender uses metric units with unit scale 1.0. The earlier `/28` correction produced dimensions roughly 3.57 times the target, reflecting the 0.28 m/stud reference estimate rather than the approved authored dimensions. The isolated model was corrected to scale `0.01` relative to the imported scale, producing `4.980 × 3.010 × 3.407` studs, with preserved proportions. |
| Ground placement | Studio-verified for Baseplate | The model's world-space lower bound was moved to Y=0 on the Baseplate at X≈130, outside the courtyard. It is not a test of an existing pedestal top or production display alignment. |
| Collision | Studio properties changed and read back | Every BasePart under the isolated model was anchored and set `CanCollide=false`, `CanTouch=false`, `CanQuery=true`. This is a display-oriented local test configuration. No physics playtest was run. |
| Rig compatibility | Partially verified | Four Bone instances survived in the MeshPart. No `Carry` Bone, Roblox `Animation` instance, or animation asset reference was found in the imported Model. The Blender action's existence does not demonstrate Roblox playback. |
| Idle animation | Not tested | No compatible Roblox Animation object/ID was available to play. |
| Carry marker | Not passed | Carry is present in the Blender source audit as a non-deforming armature bone, but no `Carry` Bone was found in the Studio import. Marker attachment/clearance cannot be validated from this import. |
| Pedestal compatibility | Not tested | The model was placed on the existing Baseplate away from the courtyard, not on a pedestal marker. No production display was replaced. |
| Cloud upload | Not verified | Current MeshId and TextureID strings were observed, but asset ownership, moderation result, and upload operation are unknown. No Open Cloud upload was performed in this attempt. `get_permissions` returned `PLACE_NOT_PUBLISHED` for this local test place, so this context cannot be used to check experience-scoped scopes. |
| Studio Output | Error observed | The atlas content failure above was the reported Output error. No other new Output error was observed in the captured Edit-mode checks. |

### Scale and placement correction applied in the isolated place

Only `Workspace.NM001_Tucklet_v003` was edited. After the earlier `/28` correction, the model was further scaled by `0.28` to a total imported-relative scale of `0.01`, matching the approved `4.98 × 3.01 × 3.41` stud dimensions. It remains anchored and non-collidable, with its bounds resting on the Baseplate at approximately `(130, 0, 0)`. The graybox folder, six-plot layout, existing courtyard Parts, gameplay scripts, Rojo configuration and other places were not edited. These unsaved local Studio edits are not applied to production. The place was left in Edit mode and was not saved by this attempt.

### Screenshots and remaining checks

The live Studio viewport was captured at three useful states during this attempt: initial oversized textured preview, oversized model against the courtyard, and corrected-scale model near the courtyard. The last capture shows Tucklet upright with the face visible, but the atlas error means it does not prove a successful textured import. Captures were returned in the session and are not currently saved as project files. No downloadable screenshot file was written into the repository.

The temporary integration sidecar directory remains `tests/tucklet-v003-import/`, where the copied FBX has its conventional `NM001_Tucklet_v003.fbm/NM001_Tucklet_v003.png` path. The queue screenshot referenced the original FBX path, so use of the corrected copy in the already-present Workspace model is not established. Next isolated work should import the temporary FBX copy through Studio Import 3D, confirm whether the image is embedded/resolved, and compare it with the current instance. If cloud asset upload is required, do it only from an authorized published test experience with the already-granted user consent and granted asset scopes. Prepare a Roblox-supported animation asset from the Blender action and preserve the Carry marker through a supported rig/export route before claiming animation or carry compatibility.

## Git and preservation status

The working tree already had extensive unrelated uncommitted changes before this resume attempt. `docs/TUCKLET_V003_ROBLOX_INTEGRATION_REPORT.md` remains untracked, consistent with its prior state. No commits, pushes, publishing, original asset modifications, snapshot overwrites, production-display changes, gameplay script changes, or Rojo mapping changes were made. The existing 003.1A snapshot was preserved.

