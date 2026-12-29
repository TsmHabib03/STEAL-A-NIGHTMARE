# Assignment 006 — gameplay sync restored in 005.1

## Post-handoff check — local import pending

Reconfirmed the primary session in Edit with all ten gameplay scripts present. No Egg or Tucklet names found in the six inspected services. Both FBXs and both PNGs matched the recorded SHA-256 values below. [Studio Edit baseline](evidence/006/Dreamyard006Baseline.jpg) is a 1145 × 743 viewport capture, not gameplay evidence.

Studio MCP get_permissions returned PLACE_NOT_PUBLISHED. The documented MCP import requires permanent cloud assets; no upload or publish attempted. Use native local Import 3D in the current unsaved 005.1 session for both FBXs, retaining textures and rig. Check Tucklet against the standalone atlas because the earlier isolated import failed texture resolution. No changes to Studio instances, scripts, persistence, or place files in this pass. No new Play, collision, multiplayer or device results. The earlier failed charge remains unresolved.

Integration points after import: NightmareClient renders the starter entitlement and sends HatchStarter; retain this single request path. CollectionService checks ownership and placement and calls CreatureModel.Create in rebuildDisplays. Measure the imported pivot before replacing the placeholder 1.45-stud offset. No approved-model hatch, award, or pedestal verification yet.

## Current handoff for Antigravity

Use the open local **Forgotten-Dreamyard-005.1-Collision.rbxl** in Edit mode, Studio session `252ceafb-16ee-48e9-816e-be36e93df830`. Leave the 0052 audit copy alone. The earlier missing-script finding below describes the state before reconnection. The original file on disk still has its recorded hash. **The sync is live and unsaved.** Reopening the original place requires reconnecting Rojo.

Rojo 7.8.1 serves `default.project.json` on loopback port 34872. The plugin showed STEAL-A-NIGHTMARE connected after Play. If disconnected, first check for the existing server. Only if absent, run `rojo serve default.project.json --address 127.0.0.1 --port 34872` from the project root. Connect the Rojo plugin in 005.1 to `localhost:34872` and check the proposed changes before accepting. Workspace is outside the mapping. Keep source edits in the checkout.

The source build passed. The following ten live scripts matched local paths, classes, byte counts and checksums after normalizing line endings. StorageConfig selects Mock.

| Edit location | Verified contents |
| --- | --- |
| ServerScriptService.NightmareServer | NightmareServer (Script), CollectionService, CreatureModel, DataStoreAdapter, MockPersistence, ProfileService, StorageConfig |
| ReplicatedStorage.NightmareShared | CreatureDefinitions, GameConfig |
| StarterPlayer.StarterPlayerScripts.NightmareClient | NightmareClient (LocalScript) |

### Single-client Studio Play with mock storage

The client displayed the 100-coin hatch control. The test invoked the existing Request RemoteFunction from the client. It did not exercise a button click. The runtime remotes are created during Play. No errors appeared in the captured client or server Output.

| Check | Observed result |
| --- | --- |
| Join | Plot_01, 100 Dream Coins, starter available, empty inventory |
| Hatch | One bound NM001, starter consumed, revision 1. **Failed charge** — 100 coins remained, expected 0 before placement |
| Repeat | Same operation ID returned the existing result. A second ID was rejected. One creature remained |
| Placement | Slot 1 accepted, revision 2. Duplicate placement rejected |
| Income | Rate 1 per second, balance rose from 100 to 103. The starting balance was incorrect |

**Persistence follow-up.** [CollectionService](../src/server/CollectionService.lua) subtracts the configured cost from the proposed profile. In [ProfileService.commit](../src/server/ProfileService.lua), both the committed and recovered-write branches use the difference between live coins and proposed coins as accrued income. A 100-to-0 purchase therefore adds 100 back. Capture the live balance before the write and carry forward only income earned during the write in both branches. Retest normal and ambiguous saves, receipt replay, a second operation ID, placement, income during a delayed write and reload. No persistence source was changed for this handoff.

After Play the six plots, four junction supports (positions, sizes, anchoring and collision/query flags) and 715 noncolliding decorative meshes matched the initial inspection. The nine protected files below matched their recorded SHA-256 values. No place save, asset import, upload or production change was performed. Rojo restores scripts only. Egg v001 and Tucklet v003 presentation, physical grounding, multiplayer, device and route tests remain open. The current creature display still uses the placeholder. The charge defect blocks economic acceptance.

## Historical inspection before reconnection

Official Roblox Studio MCP identified `Forgotten-Dreamyard-005.1-Collision.rbxl` (local, Edit, session `252ceafb-16ee-48e9-816e-be36e93df830`). The separate audit instance was listed only. Read-only Edit inspection found:

- Workspace: Camera, Baseplate, Terrain, SpawnLocation, SAN_Prototype001_GrayboxCourtyard and ForgottenDreamyard.
- ServerScriptService.NightmareServer and ReplicatedStorage.NightmareShared exist but neither contained any LuaSourceContainer. StarterPlayer had its two standard script containers with no scripts. StarterGui had no children. ServerStorage.DreamyardReview was the only ModuleScript found across the six inspected services.
- No descendants named with Egg or Tucklet were found in those services. This does not identify unnamed meshes. Approved FBX locations are linked below.

There is no running collection entry point to attach the assets to in this baseline. Reconcile the Rojo gameplay source with the primary place and coordinate with the persistence owner before syncing. Verify the mapped scripts, isolated storage mode and approved local imports before Play. Do not replace the map or create a parallel gameplay system.

## Earlier offline preflight (superseded by live inspection above)
Two Studio windows were observed: the repaired local 005.1 collision place and a separate temporary 0052 inspection copy. No Studio control tool was available. Neither live Explorer nor unsaved changes could be inspected. Confirm the gameplay-bearing target before sync. The 005.1 report documents an isolated map, not evidence of current gameplay wiring.

## Source findings

- [Client](../src/client/NightmareClient.client.lua): HatchStarter button sends HatchStarter with an operation ID. The egg is a starter entitlement; an additional inventory grant is not needed. No approved mesh was connected by this audit.
- [Collection service](../src/server/CollectionService.lua): player profile snapshots supply coins, rate, creatures and placements. Displays use the existing marker system. [Creature model](../src/server/CreatureModel.lua) builds a three-part placeholder, not the approved rig. Inspect the placement offset against the imported pivot before swapping geometry.
- Rojo maps source folders only; a successful source build would not establish that these assets exist in the open place. Preserve the four junction supports and existing controls.
- Egg: use top-level v001, not FirstPass. Tucklet: prior isolated import reported unresolved texture and no playable animation asset. See [compatibility checklist](TUCKLET_V003_COMPATIBILITY_CHECKLIST.md). No new fixes or imported instances verified.

## Evidence and pending work

No Studio changes, sync, upload, Play sessions, screenshots or new runtime passes. No existing files edited; no backups needed. Hashes below are a read-only baseline, not proof of live content. After confirming the target, back it up, stage approved assets in a separate local copy, verify sizes, orientation, texture resolution and rig, then connect presentation to existing authority. Check spawn, visible egg, one 100-coin hatch, one bound NM001, inventory, pedestal 1 grounding and coin accrual. Exercise retry and repeated placement, cross-player ownership with two clients, eight junction crossings and six routes. Capture egg, hatch, award, pedestal and map views. Single-client, multiplayer and device checks all outstanding. No new screenshot paths exist.

## Protected file SHA-256 baseline
- [Forgotten-Dreamyard-005.1-Collision.rbxl](../Forgotten-Dreamyard-005.1-Collision.rbxl): `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E`
- [blender/models/Nightmare_Egg_v001.blend](../blender/models/Nightmare_Egg_v001.blend): `FD3A05785CB4E5D549B06CC99CC3EFA4ECC77A5A6F24018EFE0328733750040E`
- [blender/exports/Nightmare_Egg_v001.fbx](../blender/exports/Nightmare_Egg_v001.fbx): `4D7F53E863F7C3D8686893E8150B0C7270A17A4BE9EDC7080E04B862E80201C7`
- [blender/exports/Nightmare_Egg_v001.fbm/Nightmare_Egg_v001_Cotton.png](../blender/exports/Nightmare_Egg_v001.fbm/Nightmare_Egg_v001_Cotton.png): `B7DF288F6AB3DC2C88CEA673D36046A3AEF7CDBD4075A63AF38D73E7311BA847`
- [assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png](../assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png): `B7DF288F6AB3DC2C88CEA673D36046A3AEF7CDBD4075A63AF38D73E7311BA847`
- [blender/models/NM001_Tucklet_v003.blend](../blender/models/NM001_Tucklet_v003.blend): `E1403DB8AA9D81BE546354AD9811719024DAB59879335FC1C57E6A2847E6320F`
- [blender/exports/NM001_Tucklet_v003.fbx](../blender/exports/NM001_Tucklet_v003.fbx): `4F9B5195281E3BECD6DA49B367D87E4EE41B2D050BE9D11C3BB8B652CAE057C9`
- [assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png](../assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png): `00532C37D387929EB47255DB7B34F48BEF5718C2BDD983E51B5096F99B4498E0`
- [default.project.json](../default.project.json): `3C6580E0255740EEE71DE9CF8B174F32B7E604006BAAB66631E2EA89AC863EF1`
