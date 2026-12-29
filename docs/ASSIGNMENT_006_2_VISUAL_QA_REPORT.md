# Assignment 006.2 — Forgotten Dreamyard visual QA

29 December 2026 · **Two presentation regressions corrected in the local [QA copy](../Assignment006_2/Dreamyard-006_2-QA.rbxl) and verified after save, close and reopen. Owner review required before promotion.**

## Recovery and scope

Initially only Economy-0061-Isolated, then Harness, was connected. After the owner reopened the isolated file, Studio MCP identified `be9d9d66-5f94-4a27-a48b-9ff1555d285b` in Edit; Windows PID 28824 confirmed the full QA path. PlaceId and GameId were zero. Unrelated Studio sessions untouched. [Original FULLMAP](../Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl) and initial copy both had SHA-256 `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B`, unlike the [earlier 006 record](../Assignment006-Isolated/evidence/UnifiedPlayCheck.json). The earlier record and current disk file are not interchangeable.

## Defects, causes and exact changes

Both approved templates were present. The embedded scripts matched root Rojo source checksums rather than the previous isolated 006 presentation. The event that caused this mismatch is unknown. No sync was run. Only the following three embedded scripts in the disposable place were restored to the isolated display implementation, verified by normalized Adler-32 after reopening (`8eab593d-3737-4809-93b9-a48c7bccca2d`):

| Before Play | Restored presentation | After Play |
|---|---|---|
| [Text-only hatch](../Assignment006_2/evidence/01-Spawn.jpg); no preview mesh in PlayerGui | [NightmareClient](../Assignment006-Isolated/src/client/NightmareClient.client.lua), 3842706262: clone approved v001 in a ViewportFrame; hide entire row on hatch | [Egg](../Assignment006_2/evidence/03-Egg.jpg): visible row, 44.08 px square preview, mesh 96823394549053, texture 102459974985872, size 2.4 × 3 × 2.4. Actual button click returned guaranteed Common Tucklet and [hid the row](../Assignment006_2/evidence/04-Hatched.jpg). |
| [Block placeholder](../Assignment006_2/evidence/02-Before.jpg): actual placement spawned QuiltBody at Y 3.45 plus StitchedCorner and ButtonEyes | [CreatureModel](../Assignment006-Isolated/src/server/CreatureModel.lua), 3022480188 clones v003. [CollectionService](../Assignment006-Isolated/src/server/CollectionService.lua), 48977822 changes display only: skip absent model and align bottom pivot directly with marker top, no placeholder lift | [Tucklet](../Assignment006_2/evidence/05-Tucklet.jpg): actual placement click, +1/s status, mesh 73096187330320, texture 107858757891066, shadow casting, noncolliding. |

Pedestal 1 remained at top Y 2.000. Pivot (15, 2, −82), yaw 180°, faces +Z toward approach. Bounds 4.980 × 3.010 × 3.407, center Y 3.505: bottom Y 2.000, zero bounds gap. Imported scale 0.01. Default third-person camera before (14.25, 8.83, −59.69), after (14.38, 8.83, −59.73); center projected on screen at (611, 286), outside the left HUD. On-screen projection does not prove an unobstructed silhouette at every angle.

## Environment, navigation and observations not classified as defects

- Reopened Play: 715 environment MeshParts, 625 SurfaceAppearances, zero collidable art meshes. Four [005.1 supports](FORGOTTEN_DREAMYARD_005_1_COLLISION_REPORT.md) 02/03/05/06 collidable at top Y 1. No geometry edits. Humanoid MoveTo from hub through each plot entrance at radius 68 in order 02, 03, 04, 05, 06, 01, returning to center between plots, then to pedestal approach: all 12 legs succeeded. Plot root Y 4.096; center 4.596. Not an exhaustive edge test.
- Elder_466 pivot (0, 22.42, 0), identity orientation. Garden mesh and combined bounds centered (0.52, 39.97, −1.51), 33.47 × 37.15 × 32.03; Ember 19.14 × 14.56 × 22.12. Trunk and branches are not separate named parts. Lower bound Y 21.397 exceeds spawn and hub camera Y 11.03 and 9.33. No physical intersection there. The [suspended landmark](FORGOTTEN_DREAMYARD_ROBLOX_INTEGRATION_REPORT.md) overhead is consistent with viewing its underside, not evidence of inverted geometry. Extreme zoom and upward angles remain open.
- Plot 01 HUD and seeing a different plot sign are compatible. Actual placement reached Plot 01. No HUD assignment changes. Brightness 2, clock 17.65, exposure +0.23, global shadows enabled; Sky, SunRays, Atmosphere, Bloom and DepthOfField present. No changes to lighting or camera (70°). At 1200 × 594 logical viewport the hatch and placement status text fit. Captures were offloaded as files; fine texture fidelity, contrast, branch detail and avatar occlusion need direct visual review. No physical device or multiplayer test.

## Inventory and next assignment

Only the QA place, this report and five unmodified Studio client captures under [evidence](../Assignment006_2/evidence/) are deliverables. No changes to source files, meshes, economy or persistence; MockPersistence and ProfileService checksums remained 3882132188 and 2765250703. StorageConfig selects Mock. No upload, publication, commit or push. Before future sync, reconcile root Rojo presentation with reviewed assets separately, without importing isolated persistence experiments. Review phone framing and high-angle tree views before considering additional changes.

Saved QA SHA-256: 4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666.

Studio MCP console returned an empty string after placement and navigation: no mesh or texture errors observed in that snapshot, not proof of a clean asset cache. QA Play stopped after captures; original hash rechecked unchanged.
