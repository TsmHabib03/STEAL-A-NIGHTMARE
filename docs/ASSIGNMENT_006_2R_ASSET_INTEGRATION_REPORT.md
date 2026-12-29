# Assignment 006.2R — Approved asset integration repair

**Blocked at live source divergence. Not approved.** 29 December 2026. The owner saw a real placeholder. The [QA place](../Assignment006_2/Dreamyard-006_2-QA.rbxl) was already in Play (Studio `8eab593d-3737-4809-93b9-a48c7bccca2d`, PID 28824, Windows absolute path verified). This session did not originate in this pass. [New client capture aimed at pedestal 1](../Assignment006_2/evidence/006_2R/01-OwnerPlay-Before.jpg); image was offloaded, not independently viewed. Direct hierarchy inspection, not the screenshot, proves the defect.

## Confirmed failure

The running client had one `Workspace.Displayed_C00000001_12314797418` containing `QuiltBody`, `StitchedCorner` and `ButtonEyes` Parts, with UI status “Selected Tucklet”. No competing Tucklet MeshPart displayed. The QA file on disk retained the [006.2 saved hash](ASSIGNMENT_006_2_VISUAL_QA_REPORT.md), but Edit had different sources:

| Embedded script | Last verified after reopen, Adler-32 | Now in Edit | Match |
|---|---:|---:|---|
| NightmareClient | 3842706262 | 906641509 | [Root client](../src/client/NightmareClient.client.lua), text-only hatch |
| CreatureModel | 3022480188 | 1715910294 | [Root model factory](../src/server/CreatureModel.lua), directly constructs blocks |
| CollectionService | 48977822 | 987309949 | [Root placement](../src/server/CollectionService.lua), placeholder lift |

Thus the wrong factory runs even though the approved assets exist. The [root Rojo mapping](../default.project.json) targets all three scripts. A sync is plausible, not proven; no Rojo window appeared in the visible MCP plugin list. No reason to change geometry. MockPersistence, ProfileService and StorageConfig checksums remained 3882132188, 2765250703 and 1839826344. Do not sync the entire earlier isolated project: its persistence files differ.

## Asset trace and limits

[Production log](ASSET_PRODUCTION_LOG.md) and [Tucklet generator](../blender/scripts/NM001_Tucklet_v003.py) identify [v003 scene](../blender/models/NM001_Tucklet_v003.blend), [FBX](../blender/exports/NM001_Tucklet_v003.fbx) and [512² atlas](../assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png). Source record: 2572 triangles, 4.98 × 3.01 × 3.407 studs, mesh and armature, −Z forward/Y up, triangulated, no leaf bones, embedded texture, baked action 1–97 at 24 fps, no NLA or all-actions. Historical Studio model scale 0.01. Live `ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003` has mesh 73096187330320, texture 107858757891066, Root, Puff, Corner_L, Corner_R, Carry, AnimationController, Animator and AnimSaves. A 97-keyframe sequence exists under `ServerStorage.RBX_ANIMSAVES.NM001_Tucklet_v003`. This does not establish playback. The currently displayed block has no rig, Carry or approved texture. Prior isolated display code clones the model but does not explicitly start idle playback.

[Egg scene](../blender/models/Nightmare_Egg_v001.blend), [FBX](../blender/exports/Nightmare_Egg_v001.fbx), [Cotton atlas](../assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png): documented StarterEgg → EggMesh, 1440 triangles, 2.4 × 3 × 2.4, mesh only, metric FBX_SCALE_UNITS, −Z forward/Y up, embedded texture, static. Previous client preview mesh 96823394549053, texture 102459974985872, not a fresh rendering check. No Blender changes, import, regeneration or substitute. These source settings are historical, not verified importer dialog settings for this instance.

## Integrity, changes and next action

Local `main` at `59ddbdede46fe4ea728843e1444552bf420d556e`; only local main ref, configured origin `https://github.com/TsmHabib03/STEAL-A-NIGHTMARE.git`. No remote branch parity claim. 15 tracked files, seven modified documents/rules, three deleted `.gitkeep` files and extensive untracked local source, places, art, tests and reports already present. No changes to these. Original SHA-256 `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B`; QA disk `4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666`. Only this report and the linked new capture created. No stop, save, sync, upload, publication, DataStore activation, commit or push.

Preserve any unsaved work separately. Stop the owner Play session, disconnect automatic Rojo sync in the QA window, and reopen the saved QA file without overwriting it with the drifted Edit content. Confirm Edit and disconnected sync before retesting. Fresh Mock hatch, 100-coin debit, preview disappearance, ownership, placement, +1/s, actual texture and Carry clearance, idle motion, ordinary camera, 12 navigation legs and four supports were not tested during this blocked pass. No after or idle screenshots claimed. No baseline changes pending owner approval.