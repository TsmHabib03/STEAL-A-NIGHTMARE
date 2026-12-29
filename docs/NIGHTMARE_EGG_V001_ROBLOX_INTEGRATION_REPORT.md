# Nightmare Egg v001 Roblox integration report

**Status · Visual approved · Isolated Studio validation plan prepared · Not imported into Studio for this task · 2026-12-28**

## Approval and asset preservation

Nightmare Egg v001 is approved as the Starter Egg visual. Approval applies to the existing top-level source and export only. The `FirstPass` directory is an archived rejected trial and is not the approved asset.

Preserved deliverables:

- `blender/models/Nightmare_Egg_v001.blend`
- `blender/exports/Nightmare_Egg_v001.fbx`
- `blender/exports/Nightmare_Egg_v001.fbm/Nightmare_Egg_v001_Cotton.png`
- `assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png`
- `blender/scripts/Nightmare_Egg_v001.py`
- `assets/eggs/Nightmare_Egg_v001/Verification.json`

Observed SHA-256 values at preparation time:

| File | SHA-256 |
| --- | --- |
| `blender/models/Nightmare_Egg_v001.blend` | `FD3A05785CB4E5D549B06CC99CC3EFA4ECC77A5A6F24018EFE0328733750040E` |
| `blender/exports/Nightmare_Egg_v001.fbx` | `4D7F53E863F7C3D8686893E8150B0C7270A17A4BE9EDC7080E04B862E80201C7` |
| FBX sidecar PNG | `B7DF288F6AB3DC2C88CEA673D36046A3AEF7CDBD4075A63AF38D73E7311BA847` |
| source atlas PNG | `B7DF288F6AB3DC2C88CEA673D36046A3AEF7CDBD4075A63AF38D73E7311BA847` |

The FBX and its `.fbm` sidecar must remain together. No file was altered for this preparation.

## Compatibility checklist review

The Tucklet checklist is applicable as a general review pattern for resolving textures, measuring imported dimensions, confirming front orientation, grounding the model and checking collision. Tucklet-specific assumptions do not transfer to this egg. The egg is static and mesh-only, has no Carry marker or animation requirement, and has a separate approved 2.4 × 3.0 × 2.4-stud target. Do not apply Tucklet's prior 0.01 correction or infer a shared FBX import multiplier.

Nightmare Egg v001 uses metric scale 1, `FBX_SCALE_UNITS`, `-Z Forward`, `Y Up`, triangles, no animation, and texture path mode `COPY` with embedding enabled. The Blender generator re-imported the FBX and verified a matching sidecar and embedded PNG bytes. This is Blender evidence only. Roblox content resolution still needs Studio validation.

## Isolated Studio test plan

Use a disposable copy of a local place that is not a production snapshot. Preserve the source place and all existing snapshots. Import the approved `blender/exports/Nightmare_Egg_v001.fbx` through Studio's native Import 3D flow with `Nightmare_Egg_v001.fbm/Nightmare_Egg_v001_Cotton.png` present beside the FBX. Do not alter or regenerate the source to troubleshoot the import. Name and contain the test instance under a clearly labeled temporary test folder outside the six-plot courtyard. Do not connect it to hatch behavior.

| Check | Procedure | Pass evidence |
| --- | --- | --- |
| Dimensions | Read MeshPart `Size` after import and account for model/world orientation. Compare width, height and depth with 2.4, 3.0 and 2.4 studs. | All axes within ±0.02 studs, preserving proportions. Record raw Studio size and any importer scale settings. Do not scale until raw measurements are captured. |
| Front orientation | Use the source face toward local -Z as reference. Capture front and three-quarter viewport angles. | Button/sleeping-eye face is forward, with local +Y upright and no unexpected 90° tilt. |
| Texture rendering | Inspect the actual MeshPart material/TextureID or SurfaceAppearance and compare the cotton weave, colored cap and stitched motif with the approved atlas. Review Output. Repeat in Play. | Atlas visibly resolves in Edit and Play, appearance matches approved render, and no content-representation or missing-sidecar error occurs. A nonempty asset ID alone is not a pass. |
| Ground placement | Place the model over a simple anchored test platform. Read world-space bounding-box bottom and top. | Bottom is within ±0.02 studs of support surface with no visible floating or clipping. Keep source bottom pivot and do not move courtyard geometry. |
| Collision | Read all BasePart properties. Set test display parts Anchored and `CanCollide=false`, `CanTouch=false`, `CanQuery=true` if the importer does not already provide those display settings. Walk an avatar through the display area in Play. | Egg remains stable and avatar is not blocked. Record original imported property values and test configuration separately. |
| Mobile readability | Evaluate at a phone-sized Studio device viewport and a normal gameplay camera distance. Inspect front, quarter and side silhouettes. | Egg shape, seam and small button/eye read clearly at intended display size, without texture flicker or excessive detail. Capture viewport evidence. |
| Import integrity | Inspect hierarchy, MeshPart count, triangle/render statistics where Studio exposes them, and Output. Save only to a new disposable test filename if saving is necessary. | One expected static mesh/model, no missing asset warning, no unintended extra objects, and the original place/snapshots remain unchanged. |

Capture Studio screenshots of the imported object, property values/dimensions, texture close-up, mobile viewport and Output. Record the exact Studio version, import preset, raw dimensions, texture reference, collision values, screenshot filenames and test-place filename. Run the checks in Edit mode first, then Play for texture persistence and avatar collision. Return Studio to Edit mode afterward.

## Gameplay boundary

The approved egg is a visual asset only. Do not create or modify hatch logic, profile mutations, price handling, remote behavior, creature award behavior, or production UI in this validation. The existing server-owned starter hatch flow remains unchanged. An egg display mount point or production presentation hookup requires a separate approved integration task.

## Current results and limitations

- Blender source and FBX checks: recorded in `assets/eggs/Nightmare_Egg_v001/Verification.json` and the asset production log.
- Visual status: owner-approved as Starter Egg.
- Roblox Studio import, dimensions, front, texture rendering, ground placement, collision and mobile readability: **not tested in this task**.
- Roblox asset upload/moderation status: **not tested**. This plan does not authorize a cloud upload.
- Gameplay integration and hatch logic: **not changed**.
- No Studio screenshots were generated by this documentation task.

Stop here until the isolated Studio integration test is performed and its actual results are added to this report.
