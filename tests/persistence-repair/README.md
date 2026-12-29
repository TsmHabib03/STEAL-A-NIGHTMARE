# Local persistence repair acceptance

This harness composes the historical deterministic suites with current root source. It never connects to a Roblox backend. All test controls stay outside production modules.

Build from the repository root in PowerShell.

```powershell
./tests/persistence-repair/BuildHarness.ps1 -OutputRoot scratch/repair-fresh
rojo build default.project.json --output scratch/repair-root.rbxlx
```

For the pre-repair comparison, pass `-SourceRoot tests/persistence-repair/fixtures/Before00612` and a different new output directory. The historical refund negative control always targets the pinned pre-accounting ProfileService fixture. Current functional recovery assertions target root source.

Open the generated Harness.rbxl in a disposable Studio. Verify PlaceId and GameId are zero, Config selects Mock and the startup runner is disabled. In fresh Play, use the Server DataModel.

```lua
require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Repair")
require(game.ServerStorage.UnitTest.RunUnitTest).poll()
require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5)
```

Run each family in fresh Play. Use nil for recovery, followed by Accounting, Repair, Lifecycle, RecoveryGate, GameContractPersistence, GameContractReadiness, GameClosure, GameReliability and GameProduction. Repeat all ten families. The expected final total is 217 case executions per repeat. Poll without case pages until Complete, then fetch every page with at most five cases per call. Bound the external suite deadline. Cases have eight-second deadlines and cleanup has three seconds.

ProcessWrite.command.lua and ProcessRead.command.lua exercise exported-record recovery in separate Studio processes. The reader requires a ProcessSeed ModuleScript returning the exported local record. It uses simulated expiry and an injected store. Follow the report's procedure and retain process identities.

PrepareRuntime.py copies an approved local gameplay place into a new directory, hashes its inputs and emits guarded Edit commands for exact current root source and approved animation poses. It refuses an existing output directory. Keep all failure controls and regression scripts in that disposable copy. The modified animation observer derives its model name from the gameplay result. GameplayPersistence.server.lua runs as an ordinary server Script to observe the same runtime owner as gameplay.

```powershell
python -m unittest discover -s tests/persistence-audit -p 'test_*.py' -v
python -m unittest discover -s tests/persistence-repair -p 'test_*.py' -v
python tests/persistence-repair/PrepareEvidence.py scratch/assignment00612 docs/evidence/assignment00612
python tests/persistence-repair/VerifyWorkspace.py
```

The last two commands verify the retained investigation run and its scratch manifests. For a new investigation, retain equivalent manifests and update the verification inputs deliberately. Case totals include overlapping assertions and repeated subjects. Backend acceptance, multi-client testing and multiplayer ownership transfers remain separate gates.

See [the report](../../docs/ASSIGNMENT_006_12_PERSISTENCE_REPAIR_REPORT.md) and [all recorded case results](../../docs/evidence/assignment00612/CASE_RESULTS.md).
