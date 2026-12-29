# Isolated 006.5 persistence contract

This candidate is unpromoted. Root source and FULLMAP use their existing implementation.

## Durable income

`AddIncome` now yields. A true return confirms a same-record `CreditIncome` write or a fresh guarded read proving the exact write. Mock mode only confirms a volatile store operation. It provides no process durability.

Each writer stream has a token, generation and increasing sequence. A retry of its latest sequence must use the same amount. Conflicting amounts and sequence gaps fail closed. `IncomeLedger` stores cumulative `Total`, gameplay `Applied`, and the latest stream identity, sequence and amount.

Gameplay revisions advance only through `Update`. Its additional income snapshot argument identifies how much journal income the proposed gameplay balance includes. The adapter retains later journal earnings. Load exposes `Coins + Total - Applied`. A later write folds the overlay into Coins without crediting it twice.

An ambiguous income write remains pending. It must be resolved before another income grant is created. A false acknowledgement is not proof that the income did not commit. Close settles pending income before saving and releasing. There is no refund path.

## Receipts

Legacy receipts written by the existing starter hatch map an operation ID to a creature ID string. Migration requires completed hatch flags and exactly one bound NM001 creature matching the result. The ID and original value are retained. Unknown strings, conflicting flags and unsupported schemas are rejected.

Current receipts contain Fingerprint, Revision and Result. Proven legacy records migrate to receipt SchemaVersion 2 with `HatchStarter:v1`, Result, MigrationRevision and a Legacy envelope. MigrationRevision identifies the migration write. It does not invent the historical purchase revision.

Migration uses the normal queued, revision-fenced commit and reconciliation path. Repeated migration is a no-op. Replays return the saved result without invoking the purchase transform. Existing receipts cannot be removed by a later mutation. The 64-entry capacity remains fail-closed and never evicts transaction history.

## Shutdown

`Shutdown()` starts or joins cleanup. Its first result is true only when all tracked profiles, acquisitions and loads have been drained. It can yield while a save is active. The third result and `GetShutdownStatus()` expose Accepted, Completed, State and Reason.

| State | Meaning |
| --- | --- |
| Open | No shutdown request has been accepted |
| CleanupPending | Shutdown accepted and tracked work remains |
| Completed | Tracked cleanup finished successfully |
| CleanupFailed | A cleanup attempt failed and can be retried |
| Incomplete | A waiting deadline expired or queue ownership prevented completion |

`AwaitShutdown(seconds)` starts cleanup in a background task and bounds the waiting caller even when an adapter yields. Timeout does not cancel the in-flight write. A later call can observe successful completion. Zero seconds permits an immediately completed drain and otherwise returns an incomplete result. There is no claim that arbitrary external network calls can be cancelled.

## Adapter boundary and integration gate

Acquire, Update and Release retain 006.4 ownership, lease, metadata, callback-replay and response-loss handling. CreditIncome adds the same ownership and metadata checks. A returned Update must be finished before a guarded read can prove it absent. An injected store model does not prove this behavior against Roblox's backend.

Real DataStore initialization stays lazy. Tests inject local stores and never call Connect against DataStoreService. A new volatile Mock instance still loses its records.

Do not promote these modules alone. Existing income callers must handle yielding, unsuccessful acknowledgement, pending income, elapsed time and request budgets. Existing hatch callers need stable operation IDs and the explicit fingerprint. Shutdown orchestration must inspect completion and use a bounded wait. Older writers can overwrite IncomeLedger, so mixed-version writes and an automatic rollback are unsafe.

The complete assessment is in the [006.5 report](../../docs/ASSIGNMENT_006_5_CRITICAL_PERSISTENCE_CLOSURE.md).
