# Isolated 006.6 persistence scheduling contract

This candidate is outside root Rojo ownership. Production and FULLMAP remain unchanged. The [006.6 report](../../docs/ASSIGNMENT_006_6_PERSISTENCE_PRODUCTION_READINESS.md) records BLOCKED integration readiness.

## Inherited guarantees

The 006.5 journal, receipt identity, revision checks and snapshot accounting are retained. AddIncome acknowledges only after confirmed durable journal credit. Unknown results retain the same sequence and amount. Receipt migration retains original operation IDs and legacy values. Arbitrary strings cannot establish a hatch fingerprint. The first Shutdown result means completed cleanup. Accepted, pending and failed cleanup remain separate observable states.

## Scheduler ownership and currency

IncomeSchedulerService.new receives ProfileService, Now, Spawn and a validated policy. It owns accrual for its tracked profiles. Production must remove the independent one-second AddIncome caller before enabling this scheduler. Concurrent independent income producers are unsupported. A mismatching income cursor fails closed.

Track requires an already loaded profile. SetRate accrues the previous rate to the current monotonic time before changing it. Pump coalesces elapsed earnings, dispatches at most the worker cap and attempts at most one operation per scanned profile. Only whole coins enter a batch. A fractional remainder carries until future accrual, with no rounding up on departure.

Pending is unacknowledged server accrual. It is separate from ProfileService.Get().Coins, cannot be spent and must be labeled pending in any projected UI. An abrupt process loss can lose accrual before acknowledgement. This is the documented checkpoint risk already present in the architecture. Confirmed acknowledged income retains the stronger P24 guarantee. A pending batch whose backend commit succeeded can reappear after recovery even if the original caller received no acknowledgement.

Each profile retains one numeric accumulator and at most one immutable batch identity. New accrual never changes that batch's amount, expected cumulative total or sequence. ReconcileIncome resolves an existing profile grant without creating another grant. GetIncomeStatus exposes confirmation counters and pending state, with no writer token. The scheduler acknowledges a batch only when those counters prove the exact expected grant. It preserves pending work through errors and bounded retries.

The isolated defaults are a 15-second batch interval, 45-second checkpoint interval, six profiles, two workers, four scheduler attempts with 2/4/8-second backoff before the fourth attempt, and a 30-second backoff cap. Exhaustion opens a circuit, retains the batch and requires explicit Resume after recovery review. This avoids indefinite automatic retry. Accrual capacity is bounded at one billion pending coins per profile. Capacity errors must stop earning gameplay until resolved. The failed interval is retained in the time cursor and is never acknowledged. These defaults require real backend and gameplay acceptance before promotion.

Due checkpoints take priority over new batches. Checkpoint commits dirty gameplay or renews a clean writer through guarded Acquire. Existing ProfileService background checkpoints are retained for compatibility. An eventual caller integration should assign periodic checkpoint ownership to this scheduler and avoid duplicate scheduling.

## Adapter request admission

Every real DataStoreAdapter UpdateAsync attempt, including Acquire, reconciliation, CreditIncome, Update and Release, passes the module's shared gate. Its providers read StandardRead and StandardWrite budgets. The local token bucket allows two initial requests and at most 60 additional requests per minute, while keeping ten requests of reported engine headroom. All canonical real adapter instances share this module-level gate. Do not deploy independently cloned adapter modules as separate budget owners.

No permit returns Deferred before Connect or a backend call. Deferral never means that an earlier ambiguous attempt failed. Existing unknown operations retain their identities. Local token admission is synchronous and non-yielding. It is conservative and cannot guarantee experience-wide or per-key quota availability. Backend throttling can still occur and follows the same bounded error path. Test stores and permit providers are injected outside production source.

## Departure and shutdown

BeginClose captures elapsed income, then stops that profile's accrual. BeginShutdown stops scheduler admission and begins closing each tracked profile. Status distinguishes acceptance, active workers, retained batches, circuits and completed cleanup. A scheduler entry is closed only after all whole pending income is confirmed and ProfileService.Close succeeds. Forget requires completed cleanup. Failed Close retains the entry.

The production orchestrator must fence RemoteFunctions, joins and other mutations first. It must drive Pump within a bounded shutdown deadline, inspect pending diagnostics and then call ProfileService.AwaitShutdown with the remaining time. It must not globally close ProfileService before scheduled income has drained, because AddIncome correctly rejects globally closing profiles. Pending acquisitions are fenced by the final service shutdown. The orchestrator must report incomplete work on timeout and allow existing ownership to expire. It cannot guarantee completion beyond Roblox's shutdown window.

No production orchestrator or gameplay caller has been integrated. The required caller migration and real backend tests remain blockers. Keeping this candidate unreferenced is the current rollback strategy.
