# Assignment 006.1R-I deterministic recovery tests

This suite tests the disposable [ProfileService](../../Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua). It never syncs the main Rojo project. The unchanged H harness remains under [economy-harness](../economy-harness/README.md).

Read the [recovery invariants](../../Assignment006-Isolated/Recovery0061I/INVARIANTS.md) and [result report](../../docs/ASSIGNMENT_006_1R_I_TRANSACTION_RECOVERY.md) before interpreting a pass. This is isolated in-memory verification. Production integration remains unauthorized.

## Build

Run from the repository root with the existing Rojo installation.

```powershell
& ./tests/economy-recovery/BuildHarness.ps1
```

The builder requires a new output directory and returns a new temporary `Harness.rbxl`. It also writes `harness.project.json` and `manifest.json` beside the place. Open this generated file in a disposable Studio instance. Leave FULLMAP, snapshots and other active assignments untouched.

Confirm in Edit that PlaceId and GameId are zero, `ServerScriptService.UnitTestRunner.Disabled` is true and `ServerStorage.UnitTest` contains the intended template. The generated StorageConfig selects Mock. The DataStore constructor is an error sentinel. No gameplay scripts, map or test RemoteFunctions are loaded.

## Run and collect

Start Play. Execute this on the server and allow the command to return immediately.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start()
```

Poll with a separate server command.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

A full run must return Complete, 50 run, 50 passed, zero failed and zero unexpected timeouts. A summary poll deliberately returns an empty cases array. Fetch diagnostic records in pages.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5)
)
```

Repeat offsets 6, 11, 16, 21, 26, 31, 36, 41 and 46. Combine the page cases with the completed summary. Each page contains at most five cases, avoiding the MCP response-size limit. Save Studio Output too. Expected injected exceptions produce warnings and traces inside passing cases.

Stop Play after collecting evidence. Use fresh Play before repeating the suite. This clears cached ModuleScripts and the intentionally abandoned production negative-control fixture.

## Groups and filters

The second argument selects a case group.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Original21")
-- Or, on a separate fresh Play
return require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Targeted")
```

The first argument is an optional literal case-name substring. For example, `.start("Flush")` runs cases whose names contain Flush. Group commands are supported for reproduction. The saved final evidence uses two full 50-case runs, each containing both groups.

Original21 maps H's 21 scenarios to I's contract. Two failed-Flush assertions now retain all earned income. Three old defect-reproduction cases now require safe barrier, reset and queue behavior. The production refund case remains an explicitly labeled negative control. The original H files are unchanged, and their separate historical rerun remains 19 passed and 2 failed.

## Architecture

- BarrierAdapter owns fresh cloned records, planned adapter outcomes, leases and operation-scoped barriers.
- Each plan has separate latched entered and released predicates. Awaiting entry never waits for release.
- Acquire, Update and Release support exceptions before or after their side effects.
- Reset rejects active operations and held leases. A permitted reset advances the epoch and rejects old handles.
- Fixture creates a fresh template and adapter per case, uses structural negative-ID player stubs, tracks workers and registers cleanup before requiring modules.
- ProfileService_Test carries the 21 original scenarios forward. TransactionRecovery_Test adds 29 targeted cases.
- RunUnitTest starts asynchronously, bounds yielding work, emits per-case Output and exposes paginated evidence.

Accounting interleavings use entry/release predicates. Deadlines guard stalled waits. They do not decide when income is earned. Adapter barriers have 2-second guards, fixture workers 3 seconds, each case 8 seconds and cleanup 3 seconds. Queue waiters have a 1-second test budget. The isolated service defaults to 5 seconds when no QueueTimeoutSeconds is supplied.

The timeout self-test intentionally catches one worker timeout. The missing-release self-test intentionally catches one named adapter deadline. Neither is an unexpected timeout. Forced external cancellation and non-yielding infinite loops are outside the service recovery contract. An adapter that can finish a storage write after its call returns requires additional outcome semantics before deployment.

## Receipt scope

The optional third Mutate argument is `{Id = stableId, Fingerprint = stablePayloadIdentity}`. It stores Fingerprint, Revision and Result atomically with the gameplay record. A replay returns the stored result without calling the transform or writing again. A mismatched fingerprint is rejected.

The isolated proposal uses a provisional 64-entry receipt ceiling, operation IDs of 1–80 bytes and fingerprints of 1–256 bytes. Existing receipts are never evicted automatically. New operations at capacity return ReceiptLimit, while existing matching receipts can still replay. These are local proposal choices requiring review before integration. Existing two-argument callers do not gain generic replay protection.

No DataStore, production gameplay, client networking, cloud durability, real reconnect, multi-client, device or performance acceptance is established by these tests.
