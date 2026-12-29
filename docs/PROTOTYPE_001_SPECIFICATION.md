# Prototype 001 · The first permanent steal

**Milestone 003.2 source cleanup · 2026-12-28 · Local gameplay slice; multiplayer matrix open**

Can two phone players understand the risk, complete a fair chase and recover from losing an ordinary Tucklet without ever losing the starter? Test that question in a six-base graybox. The [decision log](DECISION_LOG.md) records authority and open questions. [Systems A–J](GAMEPLAY_SYSTEMS.md) own behavior and timing. [Architecture](TECHNICAL_ARCHITECTURE.md) owns persistence. [Game design](GAME_DESIGN_DOCUMENT.md) owns prices and the design review.

## Scope boundary

One small courtyard, six numbered rooms, three pedestals per room, one home stand, one return mat per base and the minimum HUD. A labeled temporary visual will suffice in a later approved build. No production models or full map. No second species, random pools, Drowse, Chime, Dex, trading, upgrades, rebirth, events, premium items, offline earnings or temporary guest mode.

The one-time starter is bound. The first Milestone 003 implementation covers starter hatch, placement, passive income and collection UI. The new brief says a Starter Egg is received, while the approved economy describes spending the one-time 100-coin grant at the starter stand. The implementation resolves this as one granted egg entitlement plus the existing 100-coin hatch cost. The same stand's ordinary replacement offer, theft, durable profile storage and production protection remain outside this slice.

### Milestone 003 source and current limits

Rojo maps `src/server` to `ServerScriptService.NightmareServer`, `src/shared` to `ReplicatedStorage.NightmareShared` and `src/client` to `StarterPlayerScripts.NightmareClient`. `CollectionService` allocates one of six plot folders, validates requests, issues a unique Tucklet ID, stores three-slot placement state and settles online income. `CreatureModel` creates the graybox Tucklet visual. `MockPersistence` holds cloned records in server memory only. `NightmareClient` provides coin/rate, hatch, collection selection and place/remove controls.

This memory adapter resets when the server process ends. Temporary Studio fixture hooks were removed. The smoke test in `tests/persistence_smoke.server.lua` is stale and references removed methods, so it was not run. Two-client isolation, ordinary placement/removal, failed-save recovery, departure/rejoin and durable persistence acceptance remain open. The prior partial run is preserved as historical evidence in the [003.1A validation report](MILESTONE_003_1A_VALIDATION_REPORT.md). Follow the updated [manual local-server procedure](../tests/manual_multiplayer.md).

## Feature acceptance matrix

Record the build, session count, device, expected and actual behavior, evidence and retest result for every row. The environment-only checks for criterion 01 are complete in Studio. Multi-client, gameplay, economy, persistence and theft checks remain pending. A pending or simulated check cannot count as a live persistence pass.

| ID | Feature | Acceptance criteria |
| --- | --- | --- |
| 01 | Multiplayer courtyard | Run with 1, 2, 3 and 6 clients. Each sees the same occupied bases and chase state. All 30 directed base pairs are reachable on touch. Target 6–10 seconds unopposed per route within the 15 second carry window. Solo play requires no opponent |
| 02 | Six personal bases | Exactly six distinct home markers, six stands, six mats and 18 pedestal positions. Another player cannot place at my stand or finish at my mat. No personal objects remain after reassignment |
| 03 | Base assignment | Simultaneous joins yield one room each. A simulated seventh allocation waits without overwriting anyone. Respawn keeps the room. Departure frees it after teardown. An old generation cannot interact with a reused room | Inspected first-free allocation and PlayerRemoving release. One client got Plot_01. Two-client assignment, leave, rejoin, race and seventh-player behavior not executed |
| 04 | Tucklet only | Every individual is NM001 with a distinct persistent ID. Each profile can own at most three. Only the starter has permanent binding. A copied display never creates an extra owned individual | One unique server-issued ID observed. Other IDs, ordinary ownership and cross-player isolation not tested |
| 05 | Starter Egg | A fresh profile receives 100 coins once. The home stand shows Tucklet at 100%. Spending 100 once leaves zero coins and one bound Tucklet. Retry, reset, rejoin and lost responses never repeat grant or charge | In one-client Play: 100 initial, one successful hatch, zero remaining, duplicate rejected, one bound NM001. Restart/rejoin persistence not verified |
| 06 | Hatching and replacement | Skip reveal without changing the result. With one placed starter, 99 coins fails and 100 buys one ordinary Tucklet. Any additional owned individual disables the offer. Losing the last ordinary one reopens it |
| 07 | Pedestal placement | Slot 1 accepts only its owner's bound starter. Once placed it cannot be moved or stolen. Slots 2 and 3 require distinct owned ordinary IDs and explicit permanent-loss consent. Declining keeps storage safe. Rejoin requires renewed exposure consent | Regression found and fixed. Bound starter place on slot 1 passed; duplicate placement, invalid ID/slot and starter removal rejected. Ordinary slot/return tests unavailable without an ordinary creature. Cross-plot requests not tested with a second client |
| 08 | Dream Coins | Over 100 ready seconds with only the placed starter earn exactly 100. Three placed earn 300 in the same time. Storage and offline intervals earn zero. A transfer stops source earnings at accepted delivery and the winner earns only after placement | Rate=1/s and coins increased during a short one-client run. Multi-player independence and exact 100-second totals not measured |
| 09 | Basic UI | On a small muted touch viewport and PC, show home, coins, rate, bound and exposed labels, storage count, hatch price, shield status and one context action. Show incoming alarm above menus, carrier direction, progress, remaining time and saving state. Both players see a final outcome or pending recovery | Home, coin/rate, hatch, collection and context action rendered in Studio. Device-size accessibility and theft-specific UI remain pending |
| 10 | Theft eligibility | Require both players online, ready, mutually exposed and eligible. Reject the starter, stored items, wrong room, invalid reach, self-target, busy or protected players and full recipient. Two simultaneous thieves get at most one reservation |
| 11 | Escape and interception | Hold clear reach within 6 studs for the automatic 2 second wind-up. Walk away to interrupt. Tag within 6 studs in clear reach during carry to recover. Tag wins a same-step tie. Expiry, reset or disconnect before accepted delivery cancels. No forced camera or sustained touch |
| 12 | Permanent delivery | Reach only the thief's mat before 15 seconds. After commit the original ID is absent from the source and present once in the winner's storage. Rejoin both in reverse order and verify the same result. No automatic return or coin bounty. Replaying delivery changes nothing |
| 13 | Protection and cooldowns | First placement starts one 120 second grace period. A 20 second shield cancels wind-up but cannot undo pickup. It is reusable 90 seconds from activation. Test failed and successful thief cooldowns of 15 and 60 seconds, defender respite of 30 and 120 seconds respectively, across a normal rejoin |
| 14 | Basic persistence | Save and reload coins, grant and hatch receipts, IDs, binding, starter placement, suggested ordinary positions and deadlines. Restore to a different physical room. Failed reads never overwrite data. Two sessions cannot write the same profile concurrently | Mock adapter clones per-user tables within one server process only. No failure injection. Server restart durability, lease/concurrency and cross-room restoration are untested. No DataStore adapter implemented |
| 15 | Transfer recovery | Interrupt each durable write before and after acknowledgment. Disconnect either player during resolution. After recovery find one final decision and one owner, or block use until the decision is known. An abort never destroys an item. A stale replay cannot resurrect a former owner |

## Milestone 002 as-built graybox

**Status · Constructed and inspected in the open Studio Edit session.** The graybox is a live Workspace-only environment. No Rojo source mapping, gameplay scripts, plot assignment, interactions, creature logic or persistence were added.

    Workspace
    ├── Camera
    ├── Baseplate                         existing, preserved at 2048 × 16 × 2048
    ├── Terrain                           existing
    ├── SpawnLocation                     existing, moved to (0, 2.7, 20)
    └── SAN_Prototype001_GrayboxCourtyard [Folder, GeneratedBy=SAN_Milestone002_v1]
        ├── 00_CentralMarketAndSpawn
        │   ├── Central_Courtyard_70x70
        │   ├── Nightmare_Market_Footprint_40x40
        │   ├── Nightmare_Market_Nameplate
        │   ├── Central_Spawn_Safe_Zone_30x30
        │   ├── Central_Spawn_Marker
        │   └── Spawn_Nameplate
        ├── 01_SixRadialPathways
        │   └── Path_To_Plot_01 ... Path_To_Plot_06 (14 studs wide; lengths 26 studs for 01 and 04, approximately 20.59 studs for the others)
        └── 02_Plots
            └── Plot_01 ... Plot_06
                ├── Plot_NN_Base_Platform_56x40
                ├── Boundary_Inner_Left, Boundary_Inner_Right (center opening), Boundary_Outer, Boundary_Left, Boundary_Right
                ├── Plot_NN_Identifier
                ├── Future_Pedestal_Positions
                │   └── Pedestal_Position_01 ... Pedestal_Position_03
                └── Future_Upgrade_Space

Dimensions are in studs. The six plot centers lie at radius 78 from the hub, at 60-degree intervals. Plot centers are (0,−78), (67.55,−39), (67.55,39), (0,78), (−67.55,39) and (−67.55,−39). Each base platform is 56 × 40 × 2. The inner boundary is split into two 18-stud sections, leaving a centered 20-stud entrance aligned to its route. Three 9 × 9 marker pads sit on each platform. Each 14-stud-wide pathway lies flat at courtyard floor height and connects its matching plot to the central 70 × 70 courtyard. Routes 01 and 04 are 26 studs long. Routes 02, 03, 05 and 06 are approximately 20.59 studs long. The market footprint is 40 × 40 and the safe-zone marker is 30 × 30. The generated folder contains 78 Parts and eight SurfaceGuis after boundary splits.

Studio checks passed for the six plot folders, six connected pathways and 18 pedestal markers. A 2D rectangle separation audit found no plot-to-plot, path-to-path or plot-to-courtyard overlap and no route intersects a non-destination plot. The avatar spawned within the marked safe zone and Studio's character navigation reached Plot 01 from spawn. The longest straight-line plot-center span is 156 studs, equivalent to 9.75 seconds at 16 studs per second before acceleration or obstruction. This estimate is not a six-client timing result. Only one client was tested. No stands or return mats exist yet, and no gameplay acceptance criterion is marked complete by this environment milestone.

The existing Baseplate was preserved at its measured 2048 × 16 × 2048 size and (0,−8,0) position. Its original SpawnLocation was moved to the new safe zone. Milestone 002.1 rotated plot groups and pathways to align radial entrances, split each inner boundary into two pieces, and moved plot and central signs clear of the routes. All six avatar navigation tests passed from hub to plot in Play mode, ending within 0.7–0.84 studs of each target plot center. Studio returned to Edit mode with no reported Output errors. A local save exists at `Place1.rbxl`, 97.1 KB at verification. The requested filename `STEAL-A-NIGHTMARE-Prototype-001.rbxl` is a byte-identical copy of the Studio-saved place and was verified by SHA-256. Later milestone snapshots `STEAL-A-NIGHTMARE-Prototype-003.1.rbxl` and `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` are distinct files and were preserved. No publish or cloud save was performed. The gameplay source has not been freshly synced and saved into a new place file after Milestone 003.2 cleanup.

## Playtest sequence

1. **Solo.** Start empty, hatch, place, earn and buy the ordinary Tucklet. Decline exposure. Verify one coin per second and no available raid. Rejoin, confirm exposure and check the two-coin rate.
2. **Two players.** Prepare one ordinary display each. Wait out grace. Run a shield interruption, a tag and a successful delivery, respecting cooldowns. The winner now holds three, including the stored prize. The loser has one bound earner. Verify replacement within 100 ready seconds from zero and no attack during post-loss protection.
3. **Contention.** Try two thieves against one target using three eligible players. Run three disjoint chases with six clients. Reassign rooms during cancellation and check all participants see the same terminal results.
4. **Recovery.** Use isolated test identities and synthetic faults, then an approved isolated DataStore. Test cold restart, stale session, partial writes and missing responses. A local memory test alone cannot close checks 14–15.

## Decision gate

Ask each tester to explain the difference between the lamp and open pedestals before risking a creature. Record time to first exposure, defense opportunities by route, disconnects during raids, losses followed by exits, time to replace and time spent full without a target. Tune risk and recovery before adding higher-value creatures.

**Capacity limit.** In a two-player test a full winner can defend while the other player rebuilds and attacks. If every connected player is full, the test round ends for evaluation. Display the capacity reason. Do not erase inventory or reset profiles automatically. Decide how to handle full servers before a persistent release.

Require passing evidence for all rows, no duplicated or lost owned items, no starter loss and a usable solo recovery path. Keep persistent stealing disabled if the transfer checks fail. Approval for implementation, approval for an isolated publish and permission for a public release are separate decisions.
