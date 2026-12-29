# Assignment 006.1R-J — Production integration readiness

**Executive verdict — BLOCKED**

Reviewed on 2026-12-29. Assignment I's repair is **not ready for controlled production integration**. Its isolated accounting results remain useful evidence, while adapter, receipt and lifecycle incompatibilities require additional isolated corrections.

Eight new component-readiness checks ran twice, including a fresh-Play repeat. Each run returned **8 run, 1 passed, 7 failed, 0 unexpected timeouts**. The failures remain visible. No repair or integration was performed during this review.

A direct mock-only replacement is also blocked. The isolated service can complete an in-flight Load and accept a mutation after Shutdown has returned success. Real DataStore use has further independent blockers.

## 1. Scope, inputs and evidence

Read the complete [006.1R final completion report](ASSIGNMENT_006_1R_FINAL_COMPLETION.md), [H investigation](ASSIGNMENT_006_1R_HARNESS_INVESTIGATION.md) and [I recovery report](ASSIGNMENT_006_1R_I_TRANSACTION_RECOVERY.md). Also reviewed the project README, decision log, roadmap, Prototype 001 specification, technical architecture and persistence implementation plan. Several older architecture descriptions predate the current source. This review uses inspected source as implementation evidence.

Inspected every production profile call site, the client request flow, both production adapters, configuration, Rojo ownership, the complete I candidate and its harness. The candidate is [Recovery0061I ProfileService](../Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua). It remains byte-identical to the I-tested version.

The 50-case I results were checked against their saved evidence and matching input hashes. They were not rerun during J. I's unchanged historical H baseline remains 19/21. Its passing 21-scenario group has the five documented contract changes, and its full 50 includes harness diagnostics and a known-defect production control.

### New verification boundary

Added only [review tests](../tests/economy-readiness/README.md), documentation and evidence. They run in a minimal unpublished temporary place with no gameplay or map.

- J01 and J07 use the actual production MockPersistence source unchanged.
- J02–J04 and J08 use a generated copy of the actual DataStoreAdapter. Exactly one initializer supplies a fake store. Acquire, Update and Release callback bodies remain unchanged.
- J05 and J06 exercise the unchanged I candidate with the existing barrier adapter.
- The fake store handles cloned values, callback cancellation, a write-then-error fault and omitted metadata/user-ID returns. It does not emulate the Roblox backend, callback retries, caching, serialization, budgets or distributed timing.

The [builder](../tests/economy-readiness/BuildHarness.ps1) verifies its one-line injection seam. No real DataStoreService handle was obtained. All generated compositions select Mock. The real adapter is composed through a test-only dependency slot, so production startup is explicitly outside these component tests.

Roblox unit-testing and documentation skills were used. The dedicated generated harness Studio was returned to Edit after both runs. No visual QA Studio was operated on. A close/save prompt required saving the previous temporary I harness locally before opening J's generated place. That file was under the system temporary directory. No workspace snapshot or production place was saved.

## 2. Blocking findings

| ID | Finding and evidence | Required resolution |
| --- | --- | --- |
| B01 | Production callers use legacy string receipts and omit I's optional operation argument. J06 rejects a legacy replay with ReceiptConflict | Define legacy compatibility, canonical operation identity and one receipt owner before switching callers |
| B02 | DataStoreAdapter writes root lease fields, while I requires nested Writer. J02 stores revision 1 and debit 0 but returns false/Conflict with live revision 0 and 100 coins | Standardize the adapter envelope and migrate legacy ownership fields without dropping gameplay or receipt data |
| B03 | Release removes Writer. Retrying after its response is lost returns Conflict. J03 retains a closing profile indefinitely under that path | Make release outcome verification and repeated release safe for the same completed session |
| B04 | DataStore generation checks reject a new server's generation 1 even after release. J04 returns Conflict | Derive or validate the fencing generation atomically against stored ownership, with explicit expiry/takeover semantics |
| B05 | Load checks global closing only before yielding. J05 returns shutdown=true, loaded=true and writable=true | Fence acquisitions after every yield and include in-flight/failed acquisitions in lifecycle cleanup |
| B06 | Production Mock accepts Update after Release. J07 returns Committed, while the barrier double rejects this writer | Align mock and real adapter fencing, including released and expired sessions |
| B07 | DataStore callbacks omit existing user IDs and metadata. J08 clears both | Preserve supported associations/metadata on every successful callback |
| B08 | CollectionService discards Close/Shutdown failures, and the candidate has no automatic recovery sweep for closing or clean-pending profiles | Add lifecycle result ownership, bounded retries, pending status and recovery notifications |
| B09 | The receipt cap has no lifecycle policy or compatible pruning path. Existing receipt immutability also blocks ordinary transform-based pruning | Define retention, safe expired-request rejection, legacy decoding and availability at capacity |
| B10 | Real cloud ambiguity, serialization, lease renewal and production timing remain unvalidated. PrepareMockProfile additionally prevents DataStore startup | Finish isolated contract work first. Any cloud validation requires separately authorized isolated access |

B01–B09 include compatibility defects or missing migration behavior. B10 combines verified startup incompatibility and unexecuted platform validation. B02–B04, B06 and B07 pre-exist in production adapters. B05 and the automatic-recovery gap remain in the I candidate. A legacy replay failure is a migration gap, and does not contradict I's documented structured-receipt-only contract.

## 3. Complete inventory of I's proposed production delta

Only I's ProfileService contains proposed application changes. Comparing it with the current [production ProfileService](../src/server/ProfileService.lua) gives the following semantic inventory. Line ranges refer to the unchanged I candidate.

| Candidate location | Proposed behavior |
| --- | --- |
| 10–14 | Queue ownership becomes a coroutine reference. Add loading and acquisition-identity maps. Keep profile and generation maps |
| 37–55 | Require nonnegative integral revisions. Existing profile validation otherwise remains largely unchanged |
| 58–63 | Clone records and remove Writer from gameplay comparison and live data |
| 65–77 | Protect adapter invocation. Acquire exceptions become Unavailable, while Update/Release exceptions become Unknown |
| 79–83 | Keep backoff/jitter between remaining attempts and avoid a final unnecessary retry delay |
| 85–88 | Verify nested Writer token and generation independently of gameplay comparison |
| 90–110 | Replace enterQueue/leaveQueue with one xpcall cleanup path, bounded waiter budget, reentrant rejection and closing-state checks |
| 112–123 | Apply a matching pending revision once, retain only post-snapshot income, update checkpoint bookkeeping and clear Pending |
| 125–130 | Match validated, owned gameplay content at exactly expected revision plus one |
| 132–152 | Retain and resolve pending writes with guarded Acquire. Confirmed old revision clears the descriptor. Unexpected content/revision remains conflicted |
| 154–175 | Store expected revision, proposed record and income snapshot across attempts. Reconcile every non-confirmed result before retrying |
| 177–204 | Reuse acquisition identity across failed Load attempts, verify Writer and initialize the income counter explicitly |
| 206–214 | Reject new Load after shutdown begins, reject concurrent Load on the same Player and clean up loading state after exceptions |
| 225–265 | Add optional Id/Fingerprint, replay structured receipts, reject receipt edits, validate staged records and atomically create result receipts |
| 267–275 | Require positive integral income and retain its separate counter |
| 277–279 | Add public Reconcile |
| 281–291 | Acquire ownership before checking Dirty, reconcile pending work first and preserve all income after failed Flush |
| 293–309 | Run Close through the same queue, retain closing state on failure and permit retry |
| 322–327 | Reject MarkDirty after per-profile closing begins |

Get remains a live table accessor. PrepareMockProfile remains Mock-only. Shutdown remains a sequential pass over currently loaded profiles. The checkpoint scheduler still selects only Dirty profiles that are not Closing. Their formatting changes do not add recovery, global deadlines, lease heartbeats or acquisition draining.

I's barrier/reset changes are test-double behavior. No test reset, yield gate, fault injection, structural player or TEST_ONLY fixture belongs in production. No adapter, caller, client, configuration or Rojo mapping was repaired by I.

## 4. Receipt and transaction-safety assessment

### Identity, uniqueness and collisions

Current [CollectionService](../src/server/CollectionService.lua) lines 211–241 accept an optional client OperationId up to 80 bytes. Empty or invalid IDs become an empty string and bypass receipt creation. Any truthy existing receipt is treated as hatch success before checking action identity or payload.

The client generates a new GUID on every egg-button activation at [lines 191–195](../src/client/NightmareClient.client.lua). It does not retain the same ID across an ambiguous response, a new click or reconnect. The hatch path also bypasses the client's general busy guard. Rate limiting reduces request frequency, while multiple requests can still overlap a yielding write.

I generates no operation IDs and performs no uniqueness registration. Its scope is one loaded profile's receipt map. Matching Id/Fingerprint returns the old Result. A different fingerprint returns ReceiptConflict. Two different intents accidentally assigned the same ID and fingerprint are indistinguishable. Different users may safely use the same ID when their profiles are correctly isolated.

A migration must establish the following contract.

- Bind identity to the authenticated player's profile and a versioned action domain.
- Use one stable ID for each logical intent through transport retries and resolution.
- Compute the fingerprint on the server from allowlisted, canonical intent fields and authoritative action/offer rules.
- Include relevant creature, slot and observed-target identity for placement/removal.
- Preserve the original intent while retrying. Changing its fingerprint after a balance/revision change can incorrectly turn a retry into a conflict.
- Return a recorded result for a matching replay and reject changed-parameter reuse before any transform or projection side effect.
- Retain one-time starter entitlement checks independently of receipt transport behavior.

The current creature ID counter at CollectionService lines 222–223 is process-local. One-time starter guards limit its present exposure, but it is not a cross-process unique ID mechanism for future repeatable grants. IDs for persisted grants should be server-issued and stable for the recorded logical operation.

### Replay and caller compatibility

Production hatch writes `Receipts[operationId] = creatureId` inside its transform. I's optional API expects a structured receipt with Fingerprint, Revision and Result. J06 confirms that a legacy string receipt returns ReceiptConflict.

Adding the third Mutate argument while leaving that transform assignment intact also fails. I rejects an already-filled receipt slot before creating its own receipt. The migration must remove duplicate receipt ownership and the independent hatchReceipts success path after a compatible persistent lookup is in place.

Legacy receipts lack original commit revisions and fingerprints. A migration must preserve their IDs/results, validate the associated starter state and define a versioned legacy read/import path. It must distinguish an import revision from an unknown historical transaction revision. Inventing the original revision or treating every arbitrary legacy string as a valid modern receipt would weaken reconciliation.

Place and Remove currently supply no OperationId. Both call the two-argument Mutate API. Adding the I file alone therefore leaves them outside generic replay protection. Remove revalidates that its slot is occupied, but does not recheck the captured creature ID inside the mutation at lines 269–272. A delayed removal can affect a later occupant. Revalidate the exact target and bound status under ownership before applying an intent.

### Retention and the 64-entry ceiling

I has no automatic receipt eviction or expiry. At capacity it rejects a new receipted operation before Update. Matching replay lookup and pending reconciliation happen before the count check. Flush has no receipt-cap check.

Consequently, **the cap itself does not evict proof, duplicate a transaction or prevent reconciliation of an already pending receipt**. It creates an availability ceiling for new receipted operations. Snapshot income can still be checkpointed through Flush.

Further constraints remain.

- The count includes legacy and structured entries.
- The ceiling applies when the optional operation path appends its receipt. It is not a total-record validation limit. Two-argument transforms can add other receipts.
- The current hatch callback has its own separate 64-entry check.
- I prevents transforms from deleting or changing any existing receipt. Adding pruning inside a gameplay transform will return ReceiptConflict.
- No serialized Result type, depth, byte-size or UTF-8 contract is enforced.
- ReceiptLimit is not currently exposed as an actionable recovery condition.
- Omitting operation identity or replacing an ID after an unknown outcome must never become a capacity workaround.

Keep existing proof while defining a ProfileService-owned retention operation and a documented replay window. Safe pruning requires a way to reject expired requests, such as a durable sequence boundary or retained tombstone policy. Simply deleting old receipts permits generic old operations to execute again when business rules allow. The one-time starter guard does not establish generic idempotency.

The exact retention duration, capacity and recovery policy remain decisions for a separately scoped correction. They must be validated before enabling the receipt API for every repeated placement/removal.

### Persistence lifecycle

| Lifecycle | Assessment |
| --- | --- |
| Same module session, committed record | I's double preserves receipts and replays them once |
| Mock Close/Load in one process | Covered by I's double. Production Mock's clone/record paths also retain Receipts by inspection |
| Later revision or repeated reconciliation | Covered for I's structured receipts |
| Player reconnect through CollectionService | Not validated. Legacy prechecks, new client IDs and ignored Close failures remain |
| Server restart with production Mock | Records disappear with module/process memory. Receipts and starter grant history do not survive |
| Real DataStore restart/rejoin | No execution evidence. Envelope, generation, metadata and serialization issues block acceptance |
| Unknown result followed by process loss | Pending descriptors and uncheckpointed income are memory-only. Durable receipts and a compatible next-session loader are required for recovery |
| Rollback to old caller/source | No schema/receipt compatibility contract exists. Versioned read/import and rollback tests are required |

## 5. Flush and income-accounting assessment

### What the isolated repair establishes

I captures the uncheckpointed income counter when the proposed mutation snapshot is cloned, before a transform can yield. For a confirmed write, let I be the current counter and S its snapshot value. It retains I − S above the committed record and leaves that amount dirty.

The pending descriptor and expected-revision fence prevent a second application of the same confirmed record. Failed Flush retains both snapshot earnings and later accepted AddIncome calls. Flush rechecks Dirty after queue ownership, preventing queued clean repeats from generating redundant revisions.

The saved I results include the following examples.

| Scenario | Verified isolated result |
| --- | --- |
| Debit 100, then +7 during Update | Live/stored 7/0 at revision 1, then 7/7 at revision 2 |
| Flush +10, then +3 during success | 113/110 at revision 1, then 113/113 at revision 2 |
| Flush +10, then +3 during definite failure | 113/100 at revision 0, then 113/113 after retry |
| Ambiguous commit after prior success | Matching revision 2 accepted once |
| Income during yielding transform staging | Earnings remain pending above the committed snapshot |
| Concurrent Flush and receipt replay | One expected write for the same dirty snapshot/operation |

This preserves accepted AddIncome amounts under I's tested adapter and trusted-transform contract. No flaw in that counter arithmetic was reproduced in J. J01 also completed a candidate debit followed by income and Flush through the actual production Mock.

### Production conditions still missing

1. **Actual adapter outcomes differ.** J02 demonstrates stored/live divergence even after a successful real-adapter callback. Income arithmetic cannot make an incompatible envelope safe.
2. **The income source is outside the proof.** CollectionService's loop waits one nominal second and grants the current rate. It does not settle measured elapsed time. Scheduler delay, rate changes during pending Place/Remove and income-stop boundaries need their own policy and tests.
3. **Pending projections can be stale.** Get and GetState expose the last live record. They do not reconcile. An ambiguous placement/removal can leave display state, rate calculations and user messages inconsistent with storage until another mutation or eligible Flush resolves it. Deferred reconciliation does not itself notify CollectionService to rebuild displays.
4. **Automatic recovery is conditional on Dirty.** A first ambiguous hatch on a clean profile can retain Pending while Dirty remains false. The scheduler has no independent pending scan. Closing profiles are also skipped.
5. **Lifecycle results are ignored.** PlayerRemoving invokes Close once and discards the return value. BindToClose discards Shutdown's result. Failed closing profiles retain earnings in memory with no normal retry owner.
6. **Close is not a complete departure fence.** J05 shows an acquisition can install a profile after shutdown. CollectionService checks player presence before Load, then allocates a plot after the yielding Load without another presence check.
7. **Queues are per Player object.** They are mutual-exclusion locks with polling and a waiter budget. They have no explicit FIFO ordering and do not merge an old Player object's closing state with a new instance for the same UserId.
8. **Get returns mutable data.** Current production call sites were inspected and use AddIncome for coin increments. Future raw writes through Get/MarkDirty would bypass the income counter and queue assumptions.
9. **Crash conservation is unproven.** Live earnings remain memory-only until confirmed persistence. The nominal 60-second checkpoint and 10-second scheduler wake do not establish a hard crash-loss bound, especially during outages.
10. **Bounds cover waiters and harness tasks.** They do not bound a real storage call or force a non-returning writer to release safely. Shutdown closes profiles sequentially, while Roblox allows 30 seconds for bound shutdown functions.

Define income settlement around accepted placement/removal, unknown state, closing and server failure before claiming no lost or duplicated production income. The known original production debit-refund defect remains unchanged.

## 6. Adapter compatibility and platform assessment

### Compatibility matrix

| Concern | Production MockPersistence | Production DataStoreAdapter | I barrier double |
| --- | --- | --- | --- |
| Ownership envelope | Nested Writer | Acquire uses Writer. Update/Release switch to root LeaseToken/Generation/LeaseExpiresAt | Nested Writer throughout |
| Revision compare-and-set | Checks expected revision | Checks expected revision in UpdateAsync callback | Checks expected revision |
| Post-release Update | Still accepts matching token/generation, reproduced by J07 | Lacks Writer and rejects | Rejects through active-lease flag |
| Repeat Release after side effect | Retains Writer with expiry zero and accepts | Removes Writer, then conflicts, reproduced by J03 | Retains Writer and accepts |
| New server generation | Accepts a foreign expired/released session without a stored-generation monotonicity check | Rejects equal/lower supplied generations even after expiry/release, reproduced by J04 | Boolean lease model has no cross-process generation history |
| Lease timing | Same-owner Acquire returns before renewing. Update hardcodes 120 seconds | DateTime-based expiry with mixed representations | Lease flag and duration value, with no real expiry clock |
| Clean idle renewal | No independent heartbeat in service | No independent heartbeat in service | Not modeled |
| Ambiguity/faults | No reachable external fault controls in current production module | Calls may return Unknown/Unavailable, with an ordinary GetAsync fallback on canceled Update | Explicit planned outcomes with bounded completion |
| Serialization/metadata | Cloned Lua tables in process | Platform serialization and callback metadata rules apply | Cloned Lua tables |
| Durability | One process | Potentially durable, unselected and unverified | One fixture only |

### Exact successful-write incompatibility

A fresh DataStoreAdapter Acquire creates a nested Writer. Its first Update verifies that Writer, then saves root lease fields and removes Writer. I rejects the returned Committed record because owns requires nested Writer.

I then calls Acquire to reconcile. That callback adds Writer while leaving the root lease fields behind. I removes Writer from both gameplay records, but the stored record still contains the extra root fields. Exact comparison fails at revision Expected + 1 and returns Conflict.

J02 reproduces this sequence with live/stored coins 100/0 and revisions 0/1. It proves incompatibility in the actual callback code at a fake storage boundary. It does not prove anything about cloud availability or persistence.

### Writer generations and released leases

The service starts its generation counter in process memory. A new server normally supplies generation 1. DataStoreAdapter rejects a different token when the stored generation is greater than or equal to the supplied generation, even after lease expiry or release.

A global fencing epoch must be derived from authoritative stored state or replaced by a reviewed token/epoch protocol. Keeping a process-local counter while comparing it as a global monotonic value prevents legitimate recovery.

A separate heartbeat and lease-loss state are also needed for clean idle profiles. A token/generation match alone must not grant a released writer authority. Renewal, takeover, lease expiry and stale writer rejection must share one contract across adapters.

### UpdateAsync behavior checked against current official guidance

The [GlobalDataStore reference](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore.md) confirms that callbacks may run again on contention, cannot yield and cancel the update by returning nil. It also requires returning existing user IDs and metadata when preserving them. The current adapter's callbacks return only the record. J08 models the documented clearing behavior and reproduces that omission.

The callbacks currently contain no gameplay transform, random creature grant or remote call. That separation should be preserved. IDs, receipts and effects must not be allocated repeatedly inside a retryable callback. Acquire currently modifies the old table directly, so copy-first ownership updates and callback-retry tests are still required.

The [error guidance](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits.md) states that a failed write response does not prove the backend write failed. The [caching guidance](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching.md) calls for immediate verification reads with UseCache=false. DataStoreAdapter's fallback GetAsync at lines 63–66 supplies no options and can use cached data.

I normally reconciles through Acquire, which is another guarded UpdateAsync. The plain GetAsync fallback therefore is not its sole source of truth. Its stale-read/status classification still requires correction and tests. Do not infer a confirmed absence from an arbitrary error or local cache. I's stronger assumption that a returned storage attempt can never complete later has not been established for every real platform failure mode.

The candidate also trusts same-revision gameplay immutability. In resolvePending lines 143–147, an owned record at Expected is treated as NotCommitted without validating its full payload or comparing it with the previous committed gameplay record. A malformed or externally altered same-revision record therefore needs an explicit validation/quarantine rule before retry. This path was identified by source inspection and was not dynamically tested in J.

The [BindToClose reference](https://create.roblox.com/docs/reference/engine/classes/DataModel.md) confirms the 30-second shutdown limit. Sequential per-profile waits and unconstrained adapter latency need a shared shutdown budget.

Successful documentation excerpts are retained in [platform references](evidence/assignment0061j-platform-references.json). No DataStore access or enablement was performed.

### Startup and schema compatibility

CollectionService lines 286–290 return before Load whenever PrepareMockProfile is false. I keeps that helper Mock-only. Merely selecting DataStore would leave profiles unloaded even after adapter fixes.

The candidate uses SchemaVersion 1 while supporting both legacy and modern receipt values without a versioned decoder. valid checks Receipts only as a table. It does not validate every receipt, cap total serialized size, enforce a supported Result schema or define ownership-field migration. Sparse placements, large integers near precision limits, invalid strings, corrupt/future records and fixture markers need serialization-boundary tests. Failed validation must preserve recoverable data and clean up any acquired lease.

## 7. Assumptions that remain harness-only or unvalidated

This inventory covers the subject, dependencies and production call sites inspected for J.

| Boundary | Current evidence and missing validation |
| --- | --- |
| Ordered write completion | Fake attempts finish their effects before returning. Real ambiguous/error completion semantics require proof and tests |
| Authoritative reconciliation | Barrier reads are immediate. Backend verification, caching, contention and stale reads are absent |
| Writer envelope | I assumes nested Writer. Native adapter incompatibility is reproduced |
| Ownership lifecycle | Boolean test leases lack expiry, idle renewal, clock differences, takeover and process restart |
| Global generations | Fresh per-case state hides durable prior-server generations |
| Module/player identity | Cloned modules and structural negative-ID players do not model overlapping Player lifetimes or disconnected loads |
| Queue progress | Cooperative workers and bounded adapters do not establish FIFO fairness, forced-cancellation safety or backend latency bounds |
| Startup/shutdown | I cleanup invokes service APIs explicitly. Production admission, failed-Close ownership and shutdown deadline are separate |
| Receipt identity | Tests supply stable IDs/fingerprints. Real client/caller generation, changed payloads and retry IDs differ |
| Receipt schema | Structured-only replay does not decode production string receipts |
| Retention | One cap test establishes rejection/replay at a chosen count. No sustained operation or safe eviction protocol was tested |
| Serialization | Lua clones preserve shapes. Roblox record, receipt Result, UTF-8, sparse-table and size round trips remain unexecuted |
| Metadata/user IDs | I double omits them. J's fake-boundary failure exposes the native callback omission |
| Income generation | Tests inject exact AddIncome amounts. Elapsed-time accrual, rate transitions and accepted crash loss remain open |
| Pending UI/display state | No CollectionService, client, character, real plot, display or RemoteFunction is in I's suite |
| Caller atomicity | Test transforms are controlled. Legacy receipt assignment and delayed Remove target checks differ |
| Scheduler/budget settings | I uses a near-disabled automatic checkpoint, short retry delays and a 1-second queue budget. Production uses 60/10-second checkpoint/wake settings, 0.25-second retry base and I's 5-second default waiter budget |
| Data migration | Fresh test profiles do not cover legacy root leases, unknown receipt history, future schema or corrupt payload recovery |
| Persistence lifecycle | Fake Close/Load is not real reconnect, server restart or cross-server durability |
| Scale and UX | 1/2/6-client contention, request budget, mobile touch, pending messages and performance were not validated |
| Projection ordering | Old remote replies/events and same-revision income snapshots need a session/update ordering contract |
| Recovery operations | No operational quarantine, durable rollback, monitoring or late-response incident drill was executed |

The two GameConfig files used by I and production currently have identical SHA-256 values. This removes that particular configuration difference for the reviewed build. It does not remove the settings and composition differences above.

## 8. Exact proposed production migration

**This is a future plan requiring authorization. No step below was applied.** Preserve the current service/adapter/caller separation and make focused corrections in isolation first.

### Files and required changes

| Production file | Required future changes |
| --- | --- |
| [src/server/ProfileService.lua](../src/server/ProfileService.lua) | Port the reviewed counter, canonical comparison and exception-safe ownership changes only after isolated blockers are fixed. Fence in-flight loads against departure/shutdown. Own per-user lifecycle recovery, closing retries and pending status. Standardize adapter outcomes, renewal, receipt decoding and retention. Validate serialized receipts/results. Preserve one atomic gameplay record and one receipt owner |
| [src/server/MockPersistence.lua](../src/server/MockPersistence.lua) | Match the approved ownership, generation, release-idempotence and expiry contract. Reject post-release writes. Use configured lease duration. Keep all fault/reset/yield controls outside production |
| [src/server/DataStoreAdapter.lua](../src/server/DataStoreAdapter.lua) | Use one ownership envelope for Acquire/Update/Release, with a versioned legacy decoder. Allocate/verify authoritative epochs, renew clean leases and fence stale writers. Make release/recovery idempotent. Preserve metadata/user IDs and perform authoritative outcome verification. Classify validation/permanent/transient/conflict/unknown outcomes. Keep callbacks copy-based, non-yielding and repeatable |
| [src/server/CollectionService.lua](../src/server/CollectionService.lua) | Replace legacy receipt prechecks/assignments and session-only receipt cache with the approved ProfileService receipt API. Supply canonical action fingerprints for hatch/place/remove. Recheck exact target and authorization in the mutation. Track Pending/Closing outcomes and refresh displays/snapshots after reconciliation. Recheck player presence after Load, own failed Close retries, clear playerPlots on teardown and stop income before closure. Replace the Mock-only startup gate only within approved composition rules. Resolve the duplicated shadowing validProfile definitions as part of authoritative validation alignment |
| [src/client/NightmareClient.client.lua](../src/client/NightmareClient.client.lua) | Retain one operation ID and immutable payload while its outcome is pending. Serialize hatch submissions, handle Busy/Unknown/ReceiptLimit/Conflict distinctly and resync by operation status. Never claim definite failure from transport loss. Preserve state ordering across responses/events and expose useful recovery messages |
| [src/server/StorageConfig.lua](../src/server/StorageConfig.lua) | Keep Adapter=Mock for controlled local integration. Define reviewed queue, retry/deadline, lease-renewal and receipt-policy settings with units. Validate relationships against shutdown and storage budgets. Any DataStore namespace/selection change is a separate approved phase |

No change is presently required in NightmareServer.server.lua, CreatureModel.lua, shared balance/species configuration or default.project.json. Existing Rojo mounts already address the required production paths. Test sources remain outside those mounts. FULLMAP, protected places and the visual QA copy have no migration role.

The existing Request/StateChanged channels can carry pending acknowledgement and later confirmed results. Storage work must have bounded admission and an explicit recovery owner. A slow RemoteFunction call must not become an implicit cancellation/refund decision. Any broader networking conversion should receive its own scoped review.

### Dependency order and gates

1. **Freeze the reviewed baseline.** Preserve hashes and the current I/H artifacts. Record supported schema, legacy receipt forms, ownership formats, adapter outcomes and rollback readers.
2. **Correct adapter/lifecycle contracts in isolation.** Resolve B02–B08, including the shutdown-load race and released-writer fencing. Add callback retries, late outcomes, clean idle renewal and user-lifetime tests. Keep DataStore disabled.
3. **Define receipt migration and retention.** Resolve legacy history, namespacing, fingerprints, result serialization, cap exhaustion and expired retries. Remove overlapping receipt writers in a disposable caller copy.
4. **Verify real caller composition in a separate local test place.** Exercise actual CollectionService, client and production adapter sources with test-owned dependencies. Resolve admission, target revalidation, pending projections, income boundaries and teardown.
5. **Re-run pre-integration gates.** Require the I regression scenarios, all J checks and the additional matrix below. Preserve historical negative controls and failures as separate baselines.
6. **Review controlled mock-only integration.** Obtain explicit authorization for the exact six-file candidate and test target after the blocking code/contract gaps close. Verify the Rojo sourcemap and inspect the intended disposable target before any sync.
7. **Run post-integration regressions against actual main-tree files.** Confirm hashes, builds, caller behavior, client count and absence of test controls. Keep the active visual QA copy excluded.
8. **Treat cloud validation separately.** It requires authorization naming an isolated experience, namespace and test identities. Only then can backend ambiguity, durable restart, leases and budgets be validated. No cloud enablement is implied by a mock integration result.

Before controlled mock integration, all applicable non-cloud blockers must close. Cloud blockers may remain explicitly gated by Adapter=Mock, with no durability or DataStore-readiness claim. The reviewed candidate currently fails even that narrower gate.

## 9. Regression matrix before and after integration

All rows below are required acceptance work for their applicable phase. They were not executed by J unless explicitly identified.

| Gate | Test matrix | Required outcome |
| --- | --- | --- |
| Isolated core | I's 21 mapped scenarios and 29 targeted cases after every correction | No unexpected timeout, duplicate revision, accepted-income loss or partial gameplay commit |
| Readiness | J01–J08 with corrected contracts/readers | Every readiness assertion passes with evidence |
| Adapter parity | Acquire/Update/Release before/after side-effect faults, callback reruns, malformed responses, canceled updates, revision/content mismatches | One owned outcome, preserved metadata and safe conflict/unknown status |
| Legacy migration | String receipts, structured receipts, mixed/root/nested ownership, missing/future/corrupt fields and unknown original receipt revision | Compatible verified replay or explicit quarantine, no invented history or default overwrite |
| Identity/replay | Same ID/same intent, same ID/changed action, different users, duplicate concurrent requests, lost reply and later revision | Saved result returned once, collision rejected, no second debit/grant |
| Retention | Entries 0, 63, 64, 65, legacy entries, append without operation, long-running repeated actions and expired replay after pruning | Defined availability and expired-request rejection with no replay duplication |
| Lifecycle | Close repeated/concurrent, Release loss, load during departure/shutdown, failed acquire after lease side effect, rapid same-user reconnect | No writable late profile, stranded acquisition, ignored closing failure or plot reuse error |
| Leases | Clean idle beyond lease length, renewal failures, expired takeover, stale writer and fresh process generation | One writer and eventual legitimate recovery |
| Income | Exact accepted increments plus delayed scheduler, rate changes, unknown placement/removal, failed/successive Flush and final close | Defined settlement boundary, conserved accepted income and measured crash-loss behavior |
| Caller races | Hatch concurrency, placement contention, delayed removal after another occupant, malformed and stale requests | Ownership/entitlement checked under mutation, exact target preserved |
| UI/projections | Lost/reordered replies/events, Pending/Busy/Conflict/ReceiptLimit, resolved background write and reconnect | No false failure/success, current inventory/display/rate and stable retry identity |
| Actual integration | Build, source-map and runtime tests using main-tree files, with test-remotes/source scans | Real production composition runs the reviewed code and no test controls are integrated |
| Multiplayer/device | 1/2/6 clients, plot isolation, departure/rejoin, touch interaction and performance | Roadmap acceptance evidence with real client count |
| Authorized cloud only | Uncached verification, callback contention, throttling/budgets, restart/rejoin, shutdown and rollback-reader drill | Durable receipts/gameplay restored without duplication and clear unresolved-state handling |

The I builder maps ProductionTemplate to the main source and intentionally expects the old refund defect in its negative control. After a future integration that assertion would become obsolete. Preserve the old source as a clearly labeled historical control in a new integration harness, and add a separate positive gate against the actual main-tree source. Do not keep an old-defect expectation attached to repaired production or silently alter the historical I evidence.

Run type analysis, Rojo build and focused tests before any authorized sync, then the actual caller and multiplayer suite after sync. Fixture IDs, test controls and DataStore sentinels must remain absent from production artifacts.

## 10. Rollback and stop strategy

No rollback was executed in J. Future rollback must cover code, in-flight ownership and persisted schema.

1. **Before integration**, retain hash-verified copies of the exact six production files and their configuration, plus accepted profile/receipt fixtures and a tested compatible reader. Preserve unrelated local changes. No reset or destructive history operation is part of this plan.
2. **Stop admission first** on an unexpected accounting mismatch, stalled recovery, lease split, missing receipt or serialization failure. Stop new spending and income settlement according to the approved lifecycle policy, while retaining pending operation identity.
3. **Resolve or quarantine active writers** before replacing code. Do not force-release a writer that may still complete or reload a stateful module under an active queue.
4. **For a mock-only local integration**, stop the disposable test session, restore only authorized source/configuration files from verified copies, rebuild and retest in a new disposable session. Mock memory loss must be explicit. This is not a player-data recovery technique.
5. **For any future durable deployment**, use a tested compatible reader for both old/new receipt and lease forms. Prefer forward repair or mutation-disabled recovery when the older binary cannot preserve new state.
6. **Never restore an old profile snapshot over later legitimate transactions** as an automatic rollback. Preserve committed revisions and receipts. Refunds or other compensating changes require a separately reviewed, idempotent operation.
7. **Require a rollback drill** covering unknown writes, metadata, schema import and old/new server overlap before cloud use. Monitor queue wait, oldest pending/closing age, lease renewal, revision mismatch, write outcome, receipt occupancy and income reconciliation.

The present production ProfileService contains the known refund defect. Restoring it is a local code-reversal option with an acknowledged defect, and does not establish a safe writable durable fallback.

## 11. Executed verification and results

Both J runs used Studio `0.751.0.7511605` and the same generated input manifest. The barrier established the Load/Shutdown ordering, with deadlines used only as stall guards.

| Case | Expected readiness behavior | Actual result in both runs |
| --- | --- | --- |
| J01 | Production Mock supports candidate debit and Flush | PASS. Successful debit, then +7 and Flush, live revision 2 |
| J02 | Accept a committed native-adapter gameplay record | FAIL. false/Conflict, live/stored revisions 0/1 and coins 100/0 |
| J03 | Retry Close after Release commits but its response fails | FAIL. first Unknown, retry Conflict, profile retained |
| J04 | New server acquires a released record | FAIL. Fresh token and local generation 1 returned Conflict |
| J05 | Shutdown fences an in-flight Load | FAIL. Shutdown returned true, Load returned true, later mutation succeeded |
| J06 | Legacy receipt is compatible with proposed replay API | FAIL. ReceiptConflict with no transform invocation |
| J07 | Production Mock fences Update after Release | FAIL. Update returned Committed |
| J08 | Preserve existing key user IDs and metadata | FAIL. User-ID count became 0, metadata marker disappeared |

The [full run](evidence/assignment0061j-review-run.json), [fresh-Play repeat](evidence/assignment0061j-review-repeat.json), [first Output](evidence/assignment0061j-review-output.json), [repeat Output](evidence/assignment0061j-repeat-output.json), [compact results](evidence/assignment0061j-case-results.txt) and [test manifest](evidence/assignment0061j-test-manifest.json) retain every result.

The unchanged production Mock has no private-record inspection method. The reused fixture records a diagnostic-getter error for its two templates, while the actual assertions use public service/adapter results. Native-adapter and barrier cases retain full record diagnostics. This limits J01's independent stored-record inspection and is documented in the review README.

Reproduce with the [readiness README](../tests/economy-readiness/README.md). The generated place was `%TEMP%/SAN-0061J-795eedeb14804917966b6b09d01353f3/Harness.rbxl`. The 19 manifest input hashes were verified, including the exact one-initializer adapter seam. I's nine recorded tested inputs also still match.

No production integration, DataStore activation, real cloud test, visual QA operation, multiplayer test or standalone Luau type-analysis pass was performed. Rojo review build, evidence counts, source checks, Markdown links, whitespace and git diff --check were verified. The separate 60-second close/save-prompt wait occurred before tests and is a Studio lifecycle event, outside the test timeout counts.

## 12. SHA-256 verification

The [J baseline](evidence/assignment0061j-baseline.json) records 97 files before review work. The [integrity comparison](evidence/assignment0061j-integrity.json) verifies **97 unchanged, 0 changed**. It covers production sources, pre-existing Rojo configuration, H/I sources and tests, historical reports, FULLMAP, protected place/Blender snapshots and the visual QA copy.

| Protected artifact | Unchanged SHA-256 |
| --- | --- |
| Production ProfileService | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| Production MockPersistence | `1C7C7A8DA69C97673499FB3AC8A497F6D043DB0565AD2850CE376D24932D2E0E` |
| Production DataStoreAdapter | `1AE9D978E21BC13928F67DC86951ED753AE5FD69D39A222839BD1988398279A8` |
| H proposal | `DE6D61FA3A9AE5FC25FB4C5B6B8C0488960BDEFE3EA477B79DBEBA967E333076` |
| I candidate | `C66E95CA122ABD123C9C676B587EDE1362C8465DA4792EE9BFE92FAE72DEBF26` |
| Unified FULLMAP | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| Collision snapshot | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| Egg/Tucklet integration snapshot | `7D9D1F1FE7ABECC092BADE90F571C53FA16CC3CE33DEB5F0C99BDF19895E9E25` |
| Active visual QA copy | `4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666` |

Preservation is against J's captured baseline. The earlier I report already documents why the separate QA copy differs from its older baseline. No historical snapshot-hash equivalence beyond J's comparison is claimed.

The [J artifact hash list](evidence/assignment0061j-artifact-hashes.json) covers new review files, documentation and evidence, excluding itself. The decision log records this review without changing prior entries.

## Final decision

**BLOCKED.** The counter-based repair remains a useful isolated candidate. A production copy would leave receipt compatibility and lifecycle recovery incomplete, while native adapter use would introduce a proven committed/live divergence and recovery failures.

The immediate next repair should remain isolated and address B02–B08 plus the explicit receipt migration contract. Rerun all readiness checks and the existing accounting regressions before proposing controlled mock integration. Integration, cloud enablement and release remain separately authorized actions. No production accounting-completion claim is made.
