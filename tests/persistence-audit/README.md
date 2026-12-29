# Assignment 006.11 persistence audit

The audit runs root ProfileService, historical candidates and Readiness0066 as separate subjects. Every acceptance failure remains in the results. The report verdict is BLOCKED.

## Reproduce

From the repository root in PowerShell, build a disposable place.

```powershell
./tests/persistence-audit/BuildHarness.ps1 -OutputRoot scratch/assignment00611-reproduction
```

Open the resulting `Harness.rbxl` locally in Studio. Confirm zero PlaceId and GameId, Mock configuration and the disabled `UnitTestRunner` Script. Leave the visual QA place and FULLMAP unchanged. Run each group in fresh Play using server Command Bar commands.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Accounting")
```

The start call returns immediately. Poll separately until `status` is `Complete`.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).poll()
```

Retrieve result pages in batches of five. Advance the first argument by five until all `run` cases have been read.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5)
```

Each case has an eight-second limit and cleanup has a three-second limit. Automation also uses a ten-minute suite deadline. The queue recovery probes have a deliberate 0.2-second follow-up deadline. A failed queue probe is an acceptance failure. It is separate from the runner's unexpected-timeout count.

| Group argument | Cases | Subject |
| --- | --- | --- |
| `nil` | 50 | Readiness0066 recovery and original root refund control |
| `"Persistence"` | 50 | Historical I and current root, 25 each |
| `"RemediatedPersistence"` | 25 | Historical 006.4 subject |
| `"Review"` | 8 | Historical adapter and migration boundaries |
| `"Reliability"` | 25 | Existing 006.4 regression |
| `"Closure"` | 35 | Existing 006.5 closure |
| `"ContractPersistence"` | 25 | Explicit latest persistence contract |
| `"ContractReadiness"` | 8 | Explicit latest migration contract |
| `"Production"` | 33 | Latest income scheduling, budget and adapter contracts |
| `"Accounting"` | 16 | Current root accounting |
| `"RootReview"` | 8 | Current root Mock and native-shaped adapters |
| `"RecoveryGate"` | 12 | Current root and Readiness0066, six each |

Stop Play between groups. Repeat every group in another fresh Play session. The original negative control expects the debit-refund defect and therefore reports FAIL with the corrected root. It remains visible in the archived results.

## Baseline reproduction

The optional `-RootProfileSource` parameter accepts the baseline root source extracted from commit `ad42c30`. It replaces only the generated root subject mappings. The original SHA-256 is `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015`. Normalize Git's LF output to the recorded CRLF working-tree bytes when verifying this byte hash. All historical subjects remain unchanged.

The two earlier baseline compositions predate RecoveryGate registration. The separate before-gates manifest pins all six new scenarios to the same original root hash. The builder records every resolved source input in `audit-manifest.json` before Rojo compilation.

## Architecture and safety

The builder extends existing harnesses without editing them. Fresh module clones isolate service state and schedulers. Explicit barriers hold adapter calls and transforms at known boundaries. Generation fencing and operation-scoped release prevent stale barrier state from releasing later work. No RemoteFunction is involved.

RootRealMockTemplate uses the actual root Mock. RootNativeTemplate uses the root DataStoreAdapter with a single checked local store injection. Its normal Connect method sees the injected FakeStore and never obtains a Roblox DataStore. Retry, callback replay, metadata and lease behavior are simulated. They provide no evidence of real backend behavior.

All synchronization controls, injected stores and test configuration remain in test files and generated scratch files. Production ProfileService contains no test switches. Fixtures abandoned after a failure preserve diagnostics and are discarded with their fresh Play session. They do not operate against a real store.

Raw Studio responses are retained under the ignored `scratch/assignment00611/raw-evidence` directory. `PrepareEvidence.py` validates summary counts, every case, page completeness, repeated-run agreement and the sole expected negative-control transition. It accepts Studio's numeric-object array encoding. It aliases synthetic lease UUIDs in published evidence and retains the alias map locally. No failure is converted to a pass.

```powershell
python -m unittest discover -s tests/persistence-audit -p 'test_*.py' -v
python tests/persistence-audit/PrepareEvidence.py scratch/assignment00611
python tests/persistence-audit/VerifyWorkspace.py
```

The last command verifies the original session's manifests and scratch archives. A new session needs its own workspace baseline before modifications. The repository inspector's separate six unit tests also run during closure.

The existing Fixture cannot inspect private production Mock records through its barrier-specific diagnostic method. RootRealMock assertions read live service state. Native-shaped and barrier cases provide stored records and adapter-call diagnostics.
