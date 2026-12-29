# Forgotten Dreamyard · Assignment 005.1 collision repair

**28 December 2026 · Passed in isolated Studio Play**

[Repaired local place](../Forgotten-Dreamyard-005.1-Collision.rbxl) · [Assignment 005 baseline](FORGOTTEN_DREAMYARD_ROBLOX_INTEGRATION_REPORT.md) · [Studio measurements](../references/screenshots/Dreamyard005_1/Measurements.json) · [Paving capture](../references/screenshots/Dreamyard005_1/Junction02.jpg)

The avatar previously dipped about one stud at the outer edges of routes 02, 03, 05 and 06. After adding four invisible supports, its root stayed at Y = 4.0963 across all eight outbound and return crossings. All six hub walks and all 30 directed pathfinding tests passed. No obstruction was detected.

## Cause and geometry

The 70 × 70 plaza ends at X = ±35 on the diagonal approaches. The square end of each 14-wide path collider begins 39.91452 studs along its route. At the outer lane edge the plaza ends at (35 − 7 × 0.5) / cos(30°) ≈ 36.373 studs. This leaves a triangular gap up to 3.54 studs long. Each corrected WalkShort visual continues toward the plaza but has collision disabled. Rays in the gaps hit Baseplate at Y = 0 instead of floor Y = 1.

Added four anchored Concrete Parts under `Workspace.SAN_Prototype001_GrayboxCourtyard.01_SixRadialPathways.DiagonalSupports`. Each measures 14 × 1 × 3.8 studs, centered at radius 38.2. Each spans radii 36.3–40.1 along its route and overlaps both existing surfaces at identical top height Y = 1. This covers the worst corner without widening the lane. The parts use Default collision group, Transparency 1, CanCollide and CanQuery enabled, CanTouch and CastShadow disabled. No scripts or collision groups added.

| Part | Center X, Y, Z | Yaw | Example drop X, Z | Surface Y before → after |
|---|---|---:|---|---|
| Junction_02 | 33.0822, 0.5, −19.1 | 120° | 35.9090, −13.8038 | 0 → 1 |
| Junction_03 | 33.0822, 0.5, 19.1 | 60° | 35.9090, 13.8038 | 0 → 1 |
| Junction_05 | −33.0822, 0.5, 19.1 | −60° | −35.9090, 13.8038 | 0 → 1 |
| Junction_06 | −33.0822, 0.5, −19.1 | −120° | −35.9090, −13.8038 | 0 → 1 |

The four visual walks remain 14 × 0.495 × 24.23548. The original short colliders remain 14 × 1 × 20.58548. Studio readback matched before and after for the plaza, baseplate, six platforms, six original paths and four short paving meshes. All 715 decorative MeshParts remain noncolliding. The two Studio JPEGs from (41, 17, −17) looking at (32, 1, −18) were byte-identical, so one copy is included.

## Before and after

Studio 0.751.0.7511605 on Windows, local PlaceId and GameId 0. One Play client, default avatar speed 16 studs/s. The tests used the actual collidable world with the test character excluded from geometry probes.

| Check | Before | Repaired |
|---|---:|---:|
| Original six-route grid, Y below 0.99 | 32 / 4,710 | 0 / 4,710 |
| Dense junction grid, Y below 0.999 | 1,464 / 18,468 | 0 / 18,468 |
| Dense junction grid, Y above 1.001 | 0 | 0 |
| Horizontal rays blocked at Y = 4 | 0 / 30 | 0 / 30 |
| Avatar-size block sweeps obstructed | 0 / 24 | 0 / 24 |
| Junction clearance boxes containing colliders | 0 / 4 | 0 / 4 |
| Edge crossings reaching destination | 8 / 8 | 8 / 8 |
| Edge crossings with a root dip over 1 stud | 8 / 8 | 0 / 8 |

The original grid used offsets −6, −3, 0, 3 and 6 every 0.5 studs from hub to radius 78. The dense grid used 81 longitudinal samples from 34 through 44 at 0.125 spacing and 57 lateral samples at 0.25 spacing, with endpoints inset to ±6.99. Each affected junction had 366 low samples before repair. All dense readings were exactly Y = 1 after repair in Edit and on the Play server.

The 3.9 × 5 × 1 block sweeps ran both directions between radii 33 and 43 at offsets −5, 0 and 5. A 13.98 × 5 × 10 overlap box at each junction checked the full lane from Y = 1.05 through 6.05, including the starting region. The supports stayed below all four clearance volumes.

### Direct avatar crossings

For each affected lane, Humanoid MoveTo walked from radius 31 to 45 and back on the previously low side, six studs off center. Each run started from rest. Heartbeat recorded 30 root samples per crossing between radii 34 and 42. No jumps were commanded. No airborne or jumping frames were observed after repair.

| Plot | Minimum Y before, out / back | Minimum Y after, out / back | Maximum Y after |
|---|---|---|---:|
| 02 | 3.0496 / 3.0314 | 4.0963 / 4.0963 | 4.0963 |
| 03 | 3.0496 / 3.0671 | 4.0963 / 4.0963 | 4.0963 |
| 05 | 3.0496 / 3.0572 | 4.0963 / 4.0963 | 4.0963 |
| 06 | 3.0496 / 3.0635 | 4.0963 / 4.0963 | 4.0963 |

### Navigation regression

| Plot | Preserved X, Z | Hub walk, seconds | End distance, studs | Directed paths to other plots |
|---|---|---:|---:|---:|
| 01 | 0, −78 | 4.83 | 1.03 | 5/5 |
| 02 | 67.550, −39 | 4.83 | 0.98 | 5/5 |
| 03 | 67.550, 39 | 4.83 | 0.98 | 5/5 |
| 04 | 0, 78 | 4.88 | 1.01 | 5/5 |
| 05 | −67.550, 39 | 4.83 | 0.98 | 5/5 |
| 06 | −67.550, −39 | 4.83 | 0.97 | 5/5 |

Reset the avatar to the hub for each walk. All six MoveToFinished results were true. All 30 server paths succeeded with agent radius 2, height 5 and jumping disabled. Terrace and gate alignment error was zero on all six routes. Studio Output was empty after baseline crossings, repaired crossings and navigation. Studio returned to Edit and saved the local copy.

## Scope and remaining issues

No remaining drop was detected in the tested junctions. The existing market step and raised spawn pad remain outside this repair. The 30 computed paths establish reachability. Multiplayer, other avatar sizes, physical touch devices and timed chase runs were outside this single-client test.

The local art initially needed the existing Assignment 005 restoration helper. If paving is absent on reopening, run `print(require(game.ServerStorage.DreamyardReview)())` in this copy's Edit command bar. It returned 715 in this test. The four supports are ordinary saved Parts and do not depend on that helper.

- Original 005 SHA-256 remains `0E9A79686BBF26C69C10019F5327A8F513EEE0E04CD1118B09818E40999DFD4D`.
- Repaired copy SHA-256 is `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E`.
- No production edits, original export edits, Rojo changes, uploads, publication, commit or push. Await approval before further work.
