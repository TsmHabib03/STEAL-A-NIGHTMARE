# Assignment 006.1R-H economy harness

This server-only component harness exercises ProfileService accounting in an unpublished, generated local place. It is excluded from both existing Rojo projects. It loads neither CollectionService nor the gameplay client. Its profiles use negative structural test IDs with no relationship to connected players.

The harness does not authorize or perform production integration, DataStore access, publishing, uploads, commits or pushes. The [investigation report](../../docs/ASSIGNMENT_006_1R_HARNESS_INVESTIGATION.md) records actual results and limitations.

## Build

From the repository root, run the following PowerShell command.

```powershell
& ./tests/economy-harness/BuildHarness.ps1
```

The script requires the existing Rojo CLI. It creates a new directory under the system temporary directory, writes `harness.project.json` and `manifest.json`, then builds `Harness.rbxl`. It refuses an existing output directory. No existing place or source file is replaced.

The generated project maps the current source files directly into three templates under `ServerStorage.UnitTest`.

| Template | ProfileService | Adapter |
| --- | --- | --- |
| ProposalTemplate | Existing isolated proposal | Fresh BarrierAdapter instance |
| ProductionTemplate | Existing production source, read-only control | Fresh BarrierAdapter instance |
| LegacyTemplate | Existing isolated proposal | Existing isolated MockPersistence |

Each case clones its template before `require`. The module cache and adapter records are therefore separate for each case. The only shared gameplay configuration is the existing isolated GameConfig. Test storage configuration and the DataStore sentinel are generated outside production source. The sentinel raises an error if its constructor is ever selected.

## Run in Studio

1. Open only the newly generated `Harness.rbxl` in a disposable Studio instance. Do not open or sync either existing project into it.
2. Confirm `PlaceId` and `GameId` are zero, and `ServerScriptService.UnitTestRunner.Disabled` is true. The script is a disabled manual affordance.
3. Start Play. In the server command context, start the suite with the following expression.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start()
```

4. The start command immediately returns `Started`. Poll with a separate, short server command until `status` is `Complete` or `Error`.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

5. Save the returned JSON and Studio Output. A valid completion has 21 cases. The current proposal is expected to expose two failing regression assertions concerning ambiguous writes after prior success. These are recorded defects, and must remain visible.
6. Stop Play after every run. Some diagnostic cases intentionally reproduce an orphaned queue. Their tracked workers are cancelled, while the unchanged subject's checkpoint task is disposed by stopping Play.

For separate groups, pass `"Commit"`, `"Flush"`, `"Harness"`, `"Legacy"` or `"Queue"` to `start`. Filters are case-sensitive literal name matches. Restart Play between groups. Filtered group commands are supported by the runner, but were not separately executed during this investigation.

## Synchronization and deadlines

The normal sequence is `plan`, start the worker, `awaitEntered`, inspect the pre-write state, add income, `release`, then await completion. Entry and release are separate latched booleans. Releasing before entry is supported. Each planned adapter call has a unique label, cloned proposed record, expected revision and completion marker. An unexpected Update fails immediately.

No sleep duration selects the accounting interleaving. The tests explicitly acknowledge adapter entry before adding income. Clock deadlines only detect stuck workers. The legacy-reset reproduction intentionally waits beyond the old adapter's fallback timer to demonstrate that the old fallback no longer releases its orphaned event.

| Guard | Limit |
| --- | --- |
| Barrier entry | 2 seconds |
| Adapter release | 2 seconds |
| Worker completion | 3 seconds |
| Whole case | 8 seconds |
| Each fixture cleanup | 3 seconds |
| Studio start/poll commands used in verification | 10 seconds |

The runner cancels yielding case workers on timeout and still attempts cleanup. Diagnostic output includes call history, adapter steps, proposed records, live/stored records, revisions and exception traces. Expected timeout self-tests count as passes only after checking cancellation or the named deadline error. A tight non-yielding loop cannot be preempted by these Luau deadlines.

Real engine scheduling, `os.clock`, retry jitter and opaque GUID generation remain in the unmodified subject. Those values do not select expected balances or ordering. Elapsed durations and GUID strings can vary between otherwise equivalent runs. Lease expiry, durable storage, gameplay validation and real multiplayer behavior are outside this test double's contract.
