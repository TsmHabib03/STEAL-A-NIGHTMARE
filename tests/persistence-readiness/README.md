# Assignment 006.6 deterministic readiness checks

Run from the repository root. Keep every output in a new ignored scratch directory.

```powershell
./tests/persistence-readiness/BuildHarness.ps1 -OutputRoot scratch/assignment0066-unique/final-verified
```

Open only the generated local Harness.rbxl in a spare Studio. The manual runner is disabled. Preserve the existing FULLMAP, economy and QA windows. No backend is connected. Session barriers and injected native-shaped stores never access DataStoreService.

Start a fresh Play session for each row. Confirm that Studio reports Server availability before execution. Start asynchronously, then poll and paginate after Complete.

```lua
require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Production")
require(game.ServerStorage.UnitTest.RunUnitTest).poll()
require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5)
```

| Group argument | Subject | Cases |
| --- | --- | --- |
| Omit the argument | Readiness0066 recovery plus Root negative control | 50 |
| Persistence | Unchanged historical I Candidate and actual Root | 50 |
| RemediatedPersistence | Readiness0066, unchanged historical assertions | 25 |
| Review | Readiness0066, unchanged historical readiness assertions | 8 |
| Reliability | Existing 006.4 regressions against Readiness0066 | 25 |
| Closure | Existing 006.5 regressions against Readiness0066 | 35 |
| ContractPersistence | Explicit pending-cleanup contract | 25 |
| ContractReadiness | Proven historical hatch record | 8 |
| Production | New scheduler, gate and compatibility checks | 33 |

Each case has an eight-second deadline and each cleanup a three-second deadline. The shared runner cancels yielded workers after failures. A non-yielding infinite loop cannot be preempted by this runner. Barrier entry and release determine synchronization. Scheduler tests use an injected monotonic clock and explicit worker queue. N32 uses an actual held income callback. N33 runs six native-shaped profiles over 360 virtual seconds under one shared 60-request/minute gate, then verifies all balances and released writers.

Repeat all nine rows in separate fresh Play sessions. Retain original historical failures. Never label the controls as repaired production. For this composition the expected historical totals remain 36/50, 24/25 and 7/8. The other rows pass completely. All names, diagnostics, failures and notes are preserved in evidence.

Save tool response pages as arrays in raw-evidence/<family>-run1.json and run2.json under the output parent. Use family names from PrepareEvidence.py. This is an evidence format, with no fake result generation. The collector requires complete pages, matching run summaries, actual case counts and identical repeated outcomes. It preserves synthetic lease identity relationships through aliases and verifies every manifest hash.

```powershell
python tests/persistence-readiness/PrepareEvidence.py scratch/assignment0066-unique
./tests/persistence-readiness/BuildHarness.ps1 -OutputRoot scratch/assignment0066-unique/rebuild
python tests/persistence-readiness/VerifyWorkspace.py scratch/assignment0066-unique --rebuild scratch/assignment0066-unique/rebuild
```

Workspace verification additionally requires the root build, inspector-test log and a clean secret-scan JSON report in that output parent. It checks preservation, rebuilt generated Lua, evidence, links and whitespace.

The [production-readiness report](../../docs/ASSIGNMENT_006_6_PERSISTENCE_PRODUCTION_READINESS.md) describes the separate read-only Blender inspection and runtime probe. Reuse the unchanged [IdleProbe](../persistence-closure/IdleProbe.lua) only in Play on an inspected disposable FULLMAP copy. Stop and remove the probe before ending Play. This probe registers an existing local clip and does not generate, upload or repair animation.

This harness provides local contract evidence. Real DataStore validation, multiplayer runtime integration and approved animation conversion remain separate gates.
