# Assignment 006.5 deterministic persistence tests

Run from the repository root. These tests use an unpublished disposable local place, injected stores and explicit barriers. No cloud DataStore access is required or permitted by this procedure.

```powershell
& ./tests/persistence-closure/BuildHarness.ps1 -OutputRoot ('scratch/assignment0065-' + [guid]::NewGuid().ToString('N'))
```

Open the generated Harness.rbxl in a spare Studio. Leave production and protected place windows untouched. Start Play and confirm Server is available before executing commands. Each command should return before polling for completion.

```lua
require(game.ServerStorage.UnitTest.RunUnitTest).start()
require(game.ServerStorage.UnitTest.RunUnitTest).poll()
require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5)
```

Omitting the group runs the original 21 recovery cases plus 29 targeted cases. Explicit `Targeted` runs only 29 and is not a 50-case acceptance run. Poll every page in groups of at most five cases. Verify Complete, counts, failures and timeouts. Retain all diagnostics, including failing controls.

Stop Play and confirm Edit before every suite. Start a fresh Play session, confirm Server, and use `start(nil, group)` for the following groups. Repeat the full matrix from fresh sessions a second time.

| Group argument | Count | Subject |
| --- | --- | --- |
| omitted | 50 | 006.5 candidate with unchanged production negative control |
| Persistence | 50 | Historical I candidate and actual Root |
| RemediatedPersistence | 25 | 006.5 candidate with historical assertions |
| Review | 8 | 006.5 candidate with historical readiness fixture |
| Reliability | 25 | Existing 006.4 regression cases against 006.5 |
| Closure | 35 | New income, migration and shutdown cases |
| ContractPersistence | 25 | Explicit P10 completion contract with other historical cases retained |
| ContractReadiness | 8 | Proven legacy hatch fixture with other readiness cases retained |

Case and cleanup deadlines are eight and three seconds. Worker and barrier deadlines are three seconds. Deadlines guard progress. Entry and release barriers determine test order. `handoff` administratively expires a local lease and does not reproduce real process failure or backend lease expiry.

BuildHarness preserves historical files and generates separately named contract suites. P10's contract case requires a pending result while Load is held, a rejected late Load, eventual completed shutdown and release of the owned lease. J06's contract case supplies the hatch flags and bound creature actually written by CollectionService. The original J06 remains an expected fail-closed case and is not counted as a historical pass.

For the recorded run, raw captures and places remain in `scratch/assignment0065-1dfaf0bf1ff74537a02975a5e56c0db8`. `PrepareEvidence.py` validates all pages and both repeated runs, aliases synthetic lease GUIDs consistently, checks the tested input hashes and generates the report tables. Its final composition path names this assignment's recorded build.

```powershell
python tests/persistence-closure/PrepareEvidence.py scratch/assignment0065-1dfaf0bf1ff74537a02975a5e56c0db8
```

## Animation investigation

`InspectAnimation.py` reads the approved Blender source and imports the approved FBX into a disposable Blender process. It does not save either asset. Run it with Blender background mode and the repository and output arguments after `--`.

`IdleProbe.lua` is a standalone server module body for Play in a disposable FULLMAP copy. First hatch and place the approved creature using the existing client Request RemoteFunction. Execute the file body inside a function, retain its returned table in `shared`, then call start, poll and stop. Poll until Complete. The probe samples for one clip duration plus 0.25 seconds with a six-second upper bound. Its only created objects are the approved template clone and a temporary Animation referencing the existing saved local sequence. It does not create substitute animation data or oscillate parts.

The probe tests local registration, targets and playback. Uploaded animation permission, cross-server durability, multi-client replication and visible animation acceptance remain outside this local contract test.

See the [report](../../docs/ASSIGNMENT_006_5_CRITICAL_PERSISTENCE_CLOSURE.md) for results and remaining blockers.
