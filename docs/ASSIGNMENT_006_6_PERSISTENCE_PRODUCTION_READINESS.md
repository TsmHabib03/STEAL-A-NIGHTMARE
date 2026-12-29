# Assignment 006.6 — Persistence Production Readiness and Runtime Verification

## Executive decision

**BLOCKED for production and FULLMAP integration.**

Historical P10 and J06 are reconciled as compatibility findings. Their exact assertions remain unchanged and failing. P10 conflates accepting shutdown with completed cleanup. J06 supplies an unproven legacy string whose associated state cannot establish a starter hatch. Returning immediate completed cleanup or replaying that string as a hatch would weaken the documented ownership and transaction guarantees.

The new unpromoted Readiness0066 candidate adds elapsed-time income batching, retained batch identity, bounded retry, request admission and periodic lease maintenance. It preserves the 006.5 journal, receipt migration and transaction recovery. All prior passing candidate results remain passing in both fresh runs. Native-shaped scheduling and adapter tests pass locally. No real Roblox DataStore was accessed.

The actual Tucklet runtime check reproduced the animation blocker. Source and FBX contain scale-only breathing motion. The saved Roblox sequence is effectively static. A local track plays and loops at Idle priority with zero measured bone movement. The gameplay-placed display starts no animation track.

| Suite and actual subject | Requested target | Run 1 | Run 2 |
| --- | --- | --- | --- |
| Recovery, Readiness0066 plus Root negative control | 50/50 | 50/50 | 50/50 |
| Original persistence controls, unchanged historical I and actual Root | 50/50 | 36/50 | 36/50 |
| Remediated persistence, Readiness0066 with historical assertions | 25/25 | 24/25 | 24/25 |
| Historical adapter readiness, Readiness0066 | 8/8 | 7/8 | 7/8 |
| Existing 006.4 regressions against Readiness0066 | 25/25 | 25/25 | 25/25 |
| Existing 006.5 closure regressions against Readiness0066 | 35/35 | 35/35 | 35/35 |
| Separate explicit persistence contract | Separate evidence | 25/25 | 25/25 |
| Separate proven-receipt readiness contract | Separate evidence | 8/8 | 8/8 |
| New 006.6 scheduling, budget and compatibility cases | New evidence | 33/33 | 33/33 |

The 18 final captures contain 518 case executions, 486 passes, 32 retained historical/control failures and zero test timeouts. Every paired case name and outcome matches. There are no cleanup failures. Historical totals have not been replaced by the separate contract results.

## Repository and inspection baseline

Local main and advertised origin/main both started at `9a47a07e6504b0f8a91ae102e7bb5cc486854db3`. The [baseline inventory](evidence/assignment0066-baseline.json) records the UTC capture, branch, remote response, working tree and SHA-256 values for 483 tracked files plus 16 concurrent untracked files.

Concurrent work comprised the already modified Assignment006_2 QA place, the Assignment 007 visual audit and evidence, and the Assignment 008 visual-enhancement design. None was edited, staged or used to broaden this assignment. The existing ignored scratch/assignment0071 directory was preserved. Codex performed this work independently. No Antigravity or delegated agent was used.

README, the decision log, roadmap, Prototype 001 specification, technical architecture and prior economy/persistence reports were inspected. The history establishes the following boundaries.

| Prior report | Relevant finding retained |
| --- | --- |
| 006.1 economy audit and refund repair | Debit-to-income confusion caused the original refund defect |
| 006.1R final completion | Earlier isolated patch lacked complete yielding/Flush verification |
| 006.1R-H harness investigation | Entry/release synchronization, stale reset handles, escaped exceptions and asymmetric Writer reconciliation explained stalls and failures |
| 006.1R-I transaction recovery | Queue cleanup, revision/receipt identity and retained ambiguous proposals preserve recovery |
| 006.1R-J integration readiness | Native adapter envelopes, metadata, caller identity, legacy strings, leases and receipt capacity require coordinated integration |
| 006.3 persistence acceptance | Original controls reproduce 36/50 and earlier readiness 1/8, with separate runtime asset limitations |
| 006.4 reliability remediation | Late Load cancellation and native-shaped adapter fixes exposed P10/P24/J06 boundaries |
| 006.5 critical persistence closure | P24 journal confirmation, proven legacy migration and honest shutdown completion pass separate contracts, with income caller and real backend risks remaining |

Before changes, the connected Studio instances were the local Economy-0061-Isolated place, protected FULLMAP and an empty spare. Only the spare opened disposable harness and FULLMAP copies. Roblox MCP unit-test, documentation and permissions guidance was loaded. Official DataStore, limits, shutdown and animation documentation was read. Existing test infrastructure was reused, with its manual runner disabled.

## Historical P10 reconciliation

### Exact disagreement

P10 starts Load, holds its Acquire response, and immediately calls `ok(service.Shutdown())` before releasing the acquisition. The same case later expects Load to be rejected. Its first assertion assumes that a true Shutdown result can mean request acceptance while owned cleanup is still pending.

The architecture requires Close to release ownership only after guarded finalization. A held Acquire can still acquire a lease before returning. Declaring completed cleanup at that point would conceal tracked ownership. Blocking synchronously until completion would also deadlock this fixture because it releases the barrier only after Shutdown returns.

The original production caller invokes Shutdown inside BindToClose and ignores the return. It does not distinguish acceptance, pending cleanup, failure or timeout. The candidate's honest result therefore also exposes a real caller-integration gap, even though the old P10 expectation is obsolete under completion semantics.

### Consistent contract

- Shutdown initiates or retries shutdown. Its first boolean means all tracked profiles and acquisitions have completed cleanup.
- The status result separately exposes Accepted, Completed, State and Reason.
- A held acquisition reports accepted and incomplete. Its identity remains tracked, late Load cannot publish a writable profile, and Release must succeed before completion.
- AwaitShutdown provides a bounded wait without cancelling an in-flight write on timeout. A timeout reports incomplete work.
- Repeated shutdown and completed cleanup are idempotent. Failed save/release work remains available for a bounded caller retry.

This interpretation follows ownership safety and the user's eventual-release invariants. It was not selected solely to make the candidate pass. Returning true at the historical assertion would contradict those invariants. N30 repeats the exact held-load boundary and then requires rejected Load, successful bounded cleanup and no lease. Existing C24–C28, C31 and C35 cover the associated lifecycle failures and deadline behavior.

Historical P10 remains FAIL in both unchanged-assertion runs. The separate pending-cleanup contract passes. The production BindToClose caller still needs the orchestrator described below. Roblox documents a 30-second server shutdown window, so eventual cleanup cannot be promised after the process is terminated.

## Historical J06 reconciliation

### Historical fixture and real legacy format

Historical J06 subtracts ten coins and writes `Receipts.LEGACY = "saved-result"`. It creates no matching creature and leaves the starter entitlement and hatch flags unchanged. It then requests replay under `HatchStarter:v1` and expects success without invoking the transform.

The actual CollectionService legacy hatch debits 100, consumes the starter entitlement, sets StarterHatched, inserts a bound NM001 creature, and records the operation ID pointing to that creature ID. Historical J06 is therefore insufficient evidence of that particular legacy transaction. An arbitrary string cannot safely establish a modern action fingerprint.

### Identity-preserving behavior

The migration implementation is copied unchanged from 006.5. It retains each original operation ID and result. A proven string becomes receipt SchemaVersion 2 with Fingerprint, Result, MigrationRevision and an original-value Legacy envelope. MigrationRevision records the import write, without inventing an unknown purchase revision. Current and migrated receipts are validated together.

Repeated migration is a no-op. Matching replay returns the saved result without debiting or granting again. Changed fingerprints fail closed. Unknown writes retain their proposal and revision for reconciliation. Interrupted migration either remains absent or is recognized as the already committed import, with no second purchase transform. Unsupported or inconsistent records remain quarantined. No legacy history is deleted or evicted.

N29 reproduces historical J06 and requires ReceiptConflict, unchanged string, unchanged 90-coin post-fixture balance and an uncalled replay transform. C14–C22 and C30 exercise proven/mixed migration, replay, fingerprints, interruption, malformed partial state and repeated loading. They all pass twice. The separate proven-hatch readiness fixture passes twice. Original J06 remains FAIL in both unchanged runs.

This is a malformed acceptance fixture for the claimed starter-hatch migration. It remains a useful negative compatibility case. The migration cannot safely infer more from its stored data. The 64-entry fail-closed receipt limit is retained, with no eviction. Capacity planning remains necessary before repeatable transaction expansion.

## Income scheduling and budgeting

### Existing production concern

CollectionService accrues one income tick per second, processes players sequentially, calls AddIncome and ignores its return before sending a snapshot. Simply replacing its service with the durable yielding AddIncome would delay other players and mishandle unsuccessful acknowledgements. Six earning players would generate 360 income writes per minute before checkpoints, gameplay, reconciliation or retries.

The current [official limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits.md) list default standard server read and write limits of 60 plus 40 times player count per minute. At six players that is 300 for each category. Experience-wide limits also apply, with different formulas. UpdateAsync consumes both read and write budgets. Throttle queues are finite at 30 requests per queue. Per-key throughput and other traffic can still cause throttling below a local request-count cap.

### Isolated implementation

Readiness0066 retains the passing persistence core and adds IncomeSchedulerService, PersistenceBudget and PersistencePolicy. The complete [scheduling contract](../Assignment006-Isolated/Readiness0066/SCHEDULING_CONTRACT.md) defines the boundary.

- Track admits only loaded profiles with no pre-existing income work. The scheduler becomes their sole income producer.
- SetRate accrues the old rate through the current server time before changing it. Pump integrates elapsed time, so a delayed tick does not silently reduce earned time.
- Accrued income remains a separate pending amount. Only whole coins enter a frozen batch. Fractional remainder carries forward, with no rounding up on departure.
- A batch retains its amount, expected cumulative total and sequence while newer accrual accumulates separately.
- AddIncome still acknowledges only confirmed journal credit. ReconcileIncome resolves existing pending income without submitting a new grant. Confirmation counters prevent an ambiguous scheduler retry from creating a second grant.
- Due checkpoints take priority over new batches. Checkpoint saves dirty state or renews an idle lease through guarded Acquire. This prevents continuous income from starving lease maintenance.
- BeginClose captures the final elapsed accrual, then stops the rate. Profile Close happens only after whole pending income is confirmed. Forget requires completed cleanup.

The isolated defaults selected for validation are 15-second batches, 45-second checkpoints, six profiles and two concurrent workers. Retry uses four scheduler attempts, exponential backoff starting at two seconds and a 30-second cap. A circuit opens after exhaustion, retains the batch and requires an explicit recovery decision through Resume. Pending state is coalesced into one accumulator and one batch per profile. Capacity errors are explicit and acknowledge no excess currency.

Every real adapter UpdateAsync attempt passes one module-level shared gate, including Acquire, CreditIncome, gameplay Update, reconciliation and Release. It reads modern StandardRead and StandardWrite budgets, retains ten requests of reported headroom, and limits local admission to an initial burst of two plus 60 requests per minute. Failed admission returns Deferred before Connect or a store call. No runtime service rate-limit setting was changed. Injected test stores use injected permits, so tests never obtain a cloud store.

### Acknowledgement and risk boundary

Pending accrual is not spendable currency and must be labeled pending in any UI. The architecture already identifies passive income between checkpoints as a crash risk. This candidate retains that distinction. It does not return a successful AddIncome acknowledgement before persistence. P24 remains unchanged and passes twice. An acknowledged grant survives the tested service-loss boundary through the same-record journal. A grant committed before its response can also survive even if the caller received no acknowledgement.

An abrupt process loss can still lose accrual that has not been durably acknowledged. Claiming every projected one-second coin as durable while batching its first write would be unsupported. The production UI and caller must respect this boundary. If every second must be acknowledged durable immediately, that is a different product requirement requiring a further durable event-source design and budget evaluation.

N33 exercises six synthetic profiles through the actual isolated ProfileService and native-shaped adapter, sharing one gate. Each profile earns exactly 360 coins over 360 virtual seconds. The simulation uses 158 UpdateAsync calls including drain, ends at 460 stored coins per profile, folds each ledger exactly once and releases all writers. Startup loads add five gated calls before the measured period. This is a local model, with deterministic time and injected budgets. It does not measure backend throttling or latency.

## Retry and shutdown integration requirements

The scheduler bounds concurrent workers, retained state and automatic attempts. A held worker retains its immutable batch. Failure preserves unpaid accrual. Deferral performs no new backend operation. Ambiguity preserves the prior sequence and amount. Exceptions release worker ownership and inspect confirmation counters before any resubmission. An unexpected external income cursor is quarantined as IncomeOwnershipConflict.

The underlying service retains its bounded adapter retries and revision reconciliation. Adapter admission applies to every attempt, so nested service retries cannot bypass the local cap. Existing service jitter remains. The scheduler's deterministic backoff and injected dispatcher keep tests independent from arbitrary synchronization delays. The default real gate is shared by the canonical adapter module. Separate cloned adapter modules must not become independent budget owners in a production deployment.

Production integration remains unimplemented and requires this order.

1. Stop new gameplay commands, profile admission and rate-changing actions when shutdown begins. Keep server authority over rates and balances.
2. Capture current rates through their final monotonic time. Start scheduler shutdown while AddIncome remains available for the drain.
3. Drive bounded Pump attempts and inspect diagnostics. Never globally close ProfileService before scheduled income is settled, because AddIncome correctly rejects a globally closing service.
4. After scheduled profiles close, call ProfileService.AwaitShutdown with the remaining shutdown time to fence and drain pending acquisitions and other tracked work.
5. On timeout or an open circuit, report incomplete work, retain identity and allow unresolved ownership to expire. Do not refund, fabricate success, force-release an active writer or discard an ambiguous batch.

The current production caller still does not implement that orchestration. The scheduler exposes acceptance, worker state, pending amounts and completion, and its Close path is tested. A real bounded BindToClose and player-removal integration remains a required acceptance step. Existing ProfileService periodic checkpoints were retained for compatibility. Eventual integration must assign checkpoint ownership once, avoiding redundant scheduling.

## Real Roblox DataStore availability

The [environment record](evidence/assignment0066-environment.json) contains the read-only observations. The economy place, protected FULLMAP and disposable harness all reported PlaceId 0 and GameId 0. They are local unpublished places. The permissions tool explicitly returned PLACE_NOT_PUBLISHED. The attempted Studio API-access property read was unavailable. Its value is unknown, and no enabled/disabled claim is inferred from that result.

No connected published isolated test universe was available. The [official DataStore guide](https://create.roblox.com/docs/cloud-services/data-stores.md) requires a published experience plus Studio API access for this route, and warns that Studio can access the same stores as the live experience. This assignment prohibits publishing and unauthorized setting changes. No GetDataStore, profile read/write, store enumeration or backend permission change was attempted. Real player profiles were never accessed.

The callback implementation uses UpdateAsync with a non-yielding callback, writer token/generation and revision fencing. It returns existing user-ID associations and metadata on successful writes, preserving them on renewals and repeated Release. Its errors remain ambiguous and reconciliation uses guarded Acquire instead of cached GetAsync. Official API structure and native-shaped local behavior are compatible. Actual backend behavior remains unverified.

### Safe future backend verification plan

Use an explicitly authorized, separately published test experience with API access already approved for that test universe. Verify its place/universe identity before any call. Use a dedicated store such as SAN_0066_Test_<run> and disposable synthetic profile keys. Do not use production store names, real player keys or store enumeration. No such setup is created by this assignment.

Run profile creation, load, guarded save, reconnect and duplicate-receipt replay. Interrupt the caller before and after commit confirmation, retry the same operation, shut down within the platform window and rejoin using the same test record. Exercise two server writers, lease expiry, stale writers, budget exhaustion, response loss, callback replay, metadata retention and income batching under actual latency. Check exact final balances, revisions, receipt identities and writer ownership. Record backend results separately from mock acceptance. Keep disposable records until evidence is reviewed, then clean up only under explicit deletion authorization.

## Tucklet idle runtime findings

The approved Blender source and FBX were reinspected with the unchanged read-only InspectAnimation script in a background Blender process. No asset was saved. The [animation inventory](evidence/assignment0066-approved-animation.json) records the original Root, Puff, Corner_L, Corner_R and Carry rig, armature modifier, vertex groups and sampled curves.

Only Puff scale varies meaningfully in the inspected action. Source peaks are approximately 1.017, 1.042 and 1.019. Exported FBX peaks are approximately 1.01574, 1.04179 and 1.01791. Meaningful translation and rotation motion is absent. Thus the original action is animated, while its useful deformation is scale-based.

In a fresh disposable FULLMAP copy, the normal client hatched its starter using the original 100 coins and placed it on pedestal 1. No currency was injected. The approved model retained approximately 4.98 by 3.01 by 3.407-stud bounds and a zero-stud pedestal gap. Its AnimationController and Animator exist. Its playing-track list is empty, and the template has no Animation reference. The inspected embedded scripts contain no LoadAnimation startup path.

The unchanged IdleProbe registered only the existing saved local sequence. It contains 97 keyframes over approximately four seconds, Loop true and saved Action priority. Pose names match all five existing bones. Every saved CFrame is effectively constant, with a maximum numerical delta of about 3.55e-15. The diagnostic override sets Idle priority, looping and Play on the actual Animator. Across 256 heartbeat samples over 4.263 seconds, all five Bone.Transform maximum deltas remain zero. The track is playing and looping, with a four-second length. The [runtime evidence](evidence/assignment0066-idle-runtime.json) preserves the real hatch, placement, configuration and playback results.

Roblox's inspected Pose.CFrame and Bone.Transform APIs express position and orientation. They do not preserve these Blender scale channels through this saved CFrame sequence. The missing work is an approved animation-authoring/conversion pass that represents the intended breathing using a Roblox-supported deformation path on the approved asset. Renaming the clip, adding more identical keyframes or merely starting it cannot recover missing motion.

After that asset-specific work, the display startup path must load the approved animation once per Animator, play it with Idle priority and looping, and clean up on display destruction. Verify visible motion, bounds, rig mapping, client replication and mobile appearance. No arbitrary replacement motion, asset redesign, model replacement, upload or publication was performed here. The transient probe was stopped and removed. Play ended and the disposable FULLMAP bytes still match the protected source.

## Regression procedure and output

The [test instructions](../tests/persistence-readiness/README.md) give build commands, groups, counts, polling and replay steps. The frozen composition is scratch/assignment0066-ae9ad7227e7d416aad183b616eb26149/final-verified. Its [manifest](evidence/assignment0066-runtime-inputs.json) pins every mapped source and generated input.

Each of the nine suites ran twice in a separate fresh Play state, with eight seconds per case and three seconds per cleanup. Tests use explicit barriers, injected time and dispatch, and synthetic server-side profiles. Persistence tests bypass client RemoteFunctions. The animation check separately uses the normal client gameplay flow.

One initial scheduler development case failed because an exception before a grant required an unnecessary additional reconciliation cycle. Recovery was corrected to inspect confirmation counters, retaining a batch after ambiguity and permitting safe resubmission only when no grant began. The final case assertion was retained. Another development check identified checkpoint starvation under continuous income before final runs. Due checkpoints now have priority and N16 verifies that requirement.

A Studio transition left one launch in Edit mode before any cases executed. The mode was inspected, the command was restarted and explicit mode verification was added to the collection orchestration. This did not count as a passing suite or a test timeout. An initial animation-probe command returned no probe before sampling. The source was reread and the successful probe completed normally. Raw development captures remain in ignored scratch.

PrepareEvidence validates complete pagination, summary consistency, unique case names, counts, matching repeated outcomes and all input hashes. It preserves 532 synthetic lease identity relationships through aliases. Historical expected failures remain visible. The complete case-level tables appear below.

## Exact changes and integration decision

| Path | Isolated change |
| --- | --- |
| Readiness0066/src/server/ProfileService.lua | Copy of 006.5 plus reconciliation-only income API, confirmation status, clean lease checkpoint and early Deferred handling |
| Readiness0066/src/server/DataStoreAdapter.lua | Copy of 006.5 plus shared real-request admission and injected permit support |
| Readiness0066/src/server/IncomeJournal.lua | Byte-identical copy of 006.5 |
| Readiness0066/src/server/ReceiptMigration.lua | Byte-identical copy of 006.5 |
| Readiness0066/src/server/MockPersistence.lua | Byte-identical copy of 006.5 |
| Readiness0066/src/server/IncomeSchedulerService.lua | New elapsed accrual, coalescing, immutable batches, retries, lifecycle and diagnostics |
| Readiness0066/src/server/PersistenceBudget.lua and PersistencePolicy.lua | New shared gate algorithm and explicit isolated scheduling defaults |
| Readiness0066/SCHEDULING_CONTRACT.md | Caller, budget, acknowledgement and shutdown contract |
| tests/persistence-readiness | New composition, 33 new cases, evidence and preservation verification |
| docs/evidence/assignment0066-* | Baseline, all final results, input hashes, environment and animation evidence |
| README.md and docs/DECISION_LOG.md | Current status and authorized phase record |

Readiness0066 in this table means Assignment006-Isolated/Readiness0066. No historical source or test file was overwritten. Root production source, root Rojo mapping, FULLMAP, QA place, protected economy backups and approved assets remain unchanged. No test controls were added to production source.

### Remaining blockers

1. The original 50-control target remains 36/50 against unchanged subjects. Historical candidate assertions remain 24/25 and readiness 7/8. Reconciliation explains the compatibility gaps and does not turn their exact assertions into passes.
2. The new scheduler is tested in isolation. Production income, rate-change, UI, hatch operation-ID and shutdown callers have not been migrated or jointly validated.
3. No real backend test universe is connected. Actual throttling, server interruption, lease competition and durable rejoin require separately authorized backend verification.
4. Old writer versions can discard new ledger/receipt metadata. Mixed-version rollout and downgrade must be fenced. Receipt retention remains capped with safe rejection rather than eviction.
5. Visible idle needs supported motion authoring/conversion and a runtime startup path. Published animation permission, replication and mobile playback remain unverified.

**Do not integrate into FULLMAP.** The evidence supports a budget-aware isolated design and preserves local transaction safety. It does not establish complete production compatibility or all-green historical acceptance.

### Recommended next assignment and migration order

Use a controlled integration rehearsal in a disposable FULLMAP copy. Explicitly adopt the documented P10 completion semantics and classify malformed legacy receipts for quarantine. Port ProfileService, DataStoreAdapter, MockPersistence, IncomeJournal, ReceiptMigration and the scheduling modules together. Update CollectionService to own scheduler registration, elapsed rate boundaries, pending UI, stable operation identities, deferred-result handling and bounded shutdown orchestration. Update StorageConfig and checkpoint ownership in the same reviewed change. Keep the old writer fenced from new schema records.

Run all historical and compatibility suites, then real one-, two- and six-client rate, reconnect, departure and shutdown checks. Authorize a dedicated backend environment separately and complete its matrix before any production promotion. Carry out the approved-asset animation conversion and playback acceptance as an asset-specific portion of that follow-up. None of these future permissions is inferred from this report.

Current rollback is to leave this isolated candidate unreferenced. A future stateful rollback must first stop new commands, resolve or quarantine active batches, fence writers and retain ledger/receipt-compatible code. Do not restore old profile snapshots or downgrade an old writer over newer records. Revert reviewed source with a new commit, preserving Git history.

## SHA-256 and delivery verification

The [baseline](evidence/assignment0066-baseline.json) and [final verification](evidence/assignment0066-verification.json) record tracked and concurrent file hashes, frozen inputs, regenerated Lua, build checks, evidence consistency, document links, whitespace and secret scan. Only README and the decision log intentionally change among tracked baseline files. Concurrent work is excluded from the assignment commit.

| Protected file | SHA-256 |
| --- | --- |
| Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| backups/assignment007-20261229/Economy-0061-Isolated.rbxl | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |
| src/server/ProfileService.lua | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| src/server/DataStoreAdapter.lua | `1AE9D978E21BC13928F67DC86951ED753AE5FD69D39A222839BD1988398279A8` |
| src/server/MockPersistence.lua | `1C7C7A8DA69C97673499FB3AC8A497F6D043DB0565AD2850CE376D24932D2E0E` |

This assignment authorizes an ordinary scoped commit and main push after verification. The resulting commit and advertised remote equality are reported in the completion message. No force push, history rewrite, Roblox publication, production DataStore access or integration is performed.

## Complete final case results

The following tables are generated from the 18 validated final captures. Each pair was collected in separate fresh Play state. Test output is retained without converting failures into passes.

### recovery

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| Harness cancels a stalled yielding worker | PASS | PASS |
| Harness release before entry is latched | PASS | PASS |
| Harness missing release has a named deadline | PASS | PASS |
| Control reproduces production debit refund | PASS | PASS |
| Commit successful 100 coin debit | PASS | PASS |
| Commit preserves income during yielding debit | PASS | PASS |
| Flush succeeds and repeated clean Flush is a no op | PASS | PASS |
| Flush success preserves income after snapshot | PASS | PASS |
| Flush definite failure retains its snapshot income | PASS | PASS |
| Flush failure preserves income during write and retry succeeds | PASS | PASS |
| Commit failure permits subsequent successful debit | PASS | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | PASS | PASS |
| Commit ambiguous non write retries once | PASS | PASS |
| Flush ambiguous result preserves concurrent income | PASS | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | PASS | PASS |
| Commit ambiguous result after prior success reconciles | PASS | PASS |
| Flush ambiguous result after prior success reconciles | PASS | PASS |
| Queue drains after a normally released adapter barrier | PASS | PASS |
| Entry barrier acknowledges readiness independently of release | PASS | PASS |
| Reset rejects an active write and preserves queued Flush | PASS | PASS |
| Queue recovers after an adapter exception | PASS | PASS |
| Acquire exception retries safely | PASS | PASS |
| Acquire exhausted exceptions permit a later Load | PASS | PASS |
| Acquire exception after lease acquisition reuses the session | PASS | PASS |
| Update exception before side effect permits successful retry | PASS | PASS |
| Update exception after commit applies exactly once | PASS | PASS |
| Reconciliation acquire exception retains outcome and income | PASS | PASS |
| Release exception permits idempotent Close retry | PASS | PASS |
| Release exception after side effect is safely repeatable | PASS | PASS |
| Close retry after failed final Flush retains earnings | PASS | PASS |
| Transform exception discards partial changes and releases queue | PASS | PASS |
| Rejected mutation leaves no partial receipt or debit | PASS | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS | PASS |
| Receipt replay after later revision does not debit or grant twice | PASS | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | PASS | PASS |
| Committed receipt cannot be mutated by a later transaction | PASS | PASS |
| Concurrent replayed transaction shares one committed receipt | PASS | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | PASS | PASS |
| Failed Flush last retry preserves all income for next mutation | PASS | PASS |
| Successive ambiguous revisions conserve concurrent income | PASS | PASS |
| Failed transaction has no partial receipt and later retry succeeds | PASS | PASS |
| Reset after Close fences stale barrier handles | PASS | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | PASS | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | PASS | PASS |
| Reentrant mutation rejects safely without queue corruption | PASS | PASS |
| Income during transaction staging remains pending after commit | PASS | PASS |
| Receipt replay survives Close and Load in the mock session | PASS | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | PASS | PASS |
| Receipt capacity rejects a new operation while replay remains valid | PASS | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | PASS | PASS |

### controls

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| Candidate P01 new profile | PASS | PASS |
| Candidate P02 existing profile | PASS | PASS |
| Candidate P03 successful save and reload | PASS | PASS |
| Candidate P04 failed save retains income | PASS | PASS |
| Candidate P05 retry after failed save and reload | PASS | PASS |
| Candidate P06 player departure saves before reload | PASS | PASS |
| Candidate P07 departure failure then successful retry | PASS | PASS |
| Candidate P08 shutdown saves loaded profiles | PASS | PASS |
| Candidate P09 shutdown rejects later Load | PASS | PASS |
| Candidate P10 shutdown fences pending Load | FAIL | FAIL |
| Candidate P11 departure during held transaction | PASS | PASS |
| Candidate P12 interrupted committed transaction reloads | PASS | PASS |
| Candidate P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Candidate P14 duplicate receipt after reload | PASS | PASS |
| Candidate P15 receipt after later revision and reload | PASS | PASS |
| Candidate P16 receipt fingerprint mismatch | PASS | PASS |
| Candidate P17 conflicting revision fences stale write | PASS | PASS |
| Candidate P18 concurrent players remain independent | PASS | PASS |
| Candidate P19 active session ownership conflict | PASS | PASS |
| Candidate P20 stale writer after explicit handoff | PASS | PASS |
| Candidate P21 failed Flush with concurrent income | PASS | PASS |
| Candidate P22 repeated Flush and income are conserved | PASS | PASS |
| Candidate P23 successful 100 coin debit | PASS | PASS |
| Candidate P24 acknowledged income survives interruption | FAIL | FAIL |
| Candidate P25 boundary fresh mock has no durability | PASS | PASS |
| Root P01 new profile | PASS | PASS |
| Root P02 existing profile | PASS | PASS |
| Root P03 successful save and reload | PASS | PASS |
| Root P04 failed save retains income | FAIL | FAIL |
| Root P05 retry after failed save and reload | FAIL | FAIL |
| Root P06 player departure saves before reload | PASS | PASS |
| Root P07 departure failure then successful retry | PASS | PASS |
| Root P08 shutdown saves loaded profiles | PASS | PASS |
| Root P09 shutdown rejects later Load | FAIL | FAIL |
| Root P10 shutdown fences pending Load | FAIL | FAIL |
| Root P11 departure during held transaction | FAIL | FAIL |
| Root P12 interrupted committed transaction reloads | PASS | PASS |
| Root P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Root P14 duplicate receipt after reload | FAIL | FAIL |
| Root P15 receipt after later revision and reload | FAIL | FAIL |
| Root P16 receipt fingerprint mismatch | FAIL | FAIL |
| Root P17 conflicting revision fences stale write | PASS | PASS |
| Root P18 concurrent players remain independent | FAIL | FAIL |
| Root P19 active session ownership conflict | PASS | PASS |
| Root P20 stale writer after explicit handoff | PASS | PASS |
| Root P21 failed Flush with concurrent income | FAIL | FAIL |
| Root P22 repeated Flush and income are conserved | PASS | PASS |
| Root P23 successful 100 coin debit | FAIL | FAIL |
| Root P24 acknowledged income survives interruption | FAIL | FAIL |
| Root P25 boundary fresh mock has no durability | PASS | PASS |

### historical-remediated

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| Readiness0066 P01 new profile | PASS | PASS |
| Readiness0066 P02 existing profile | PASS | PASS |
| Readiness0066 P03 successful save and reload | PASS | PASS |
| Readiness0066 P04 failed save retains income | PASS | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS | PASS |
| Readiness0066 P06 player departure saves before reload | PASS | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS | PASS |
| Readiness0066 P10 shutdown fences pending Load | FAIL | FAIL |
| Readiness0066 P11 departure during held transaction | PASS | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS | PASS |
| Readiness0066 P19 active session ownership conflict | PASS | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS | PASS |

### historical-readiness

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL |
| J07 isolated 006.6 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |

### existing25

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| R01 successful debit persists exactly once | PASS | PASS |
| R02 income during yielding commit remains live and flushable | PASS | PASS |
| R03 failed Flush retains all income for retry | PASS | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS | PASS |
| R05 transform exception releases queue for a later mutation | PASS | PASS |
| R06 adapter exception releases queue for a later mutation | PASS | PASS |
| R07 shutdown fences a pending acquisition | PASS | PASS |
| R08 native adapter preserves user IDs and metadata | PASS | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS | PASS |
| R10 Close during Load reports pending and prevents publication | PASS | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS | PASS |
| R13 failed shutdown save retries without losing earnings | PASS | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS | PASS |
| R16 callback replay commits one debit and one revision | PASS | PASS |
| R17 callback replay observes a revision conflict | PASS | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS | PASS |
| R19 native exception before update permits subsequent success | PASS | PASS |
| R20 release retry succeeds and released Update is rejected | PASS | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS | PASS |
| R23 Update and Release retain metadata through response loss | PASS | PASS |
| R24 native receipt replay after later write remains idempotent | PASS | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS | PASS |

### closure

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| C01 acknowledged income reloads without Flush | PASS | PASS |
| C02 income acknowledgement follows its storage barrier | PASS | PASS |
| C03 uncommitted income response retries once | PASS | PASS |
| C04 income response lost after commit reconciles once | PASS | PASS |
| C05 unreadable committed income retries idempotently | PASS | PASS |
| C06 income during held commit survives reload | PASS | PASS |
| C07 yielding Flush applies only its income watermark | PASS | PASS |
| C08 failed Flush income survives interruption | PASS | PASS |
| C09 debit includes acknowledged income once | PASS | PASS |
| C10 changed income replay conflicts | PASS | PASS |
| C11 old income sequence is fenced | PASS | PASS |
| C12 native journal callback replay preserves metadata | PASS | PASS |
| C13 expired income writer cannot grant | PASS | PASS |
| C14 proven legacy hatch migrates and replays | PASS | PASS |
| C15 repeated migration is idempotent | PASS | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS | PASS |
| C19 interrupted migration reconciles once | PASS | PASS |
| C20 failed migration preserves original history | PASS | PASS |
| C21 migration survives repeated loading | PASS | PASS |
| C22 malformed partial migration changes no receipt | PASS | PASS |
| C23 empty shutdown is accepted and completed | PASS | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS | PASS |
| C25 concurrent shutdown reports active cleanup | PASS | PASS |
| C26 failed shutdown save reports failure and recovers | PASS | PASS |
| C27 shutdown timeout stays incomplete | PASS | PASS |
| C28 shutdown during income retains lease until retry | PASS | PASS |
| C29 invalid income is rejected without credit | PASS | PASS |
| C30 migration retry before commit preserves identity | PASS | PASS |
| C31 failed Load cleanup reports failure until retried | PASS | PASS |
| C32 reload between income commit and acknowledgement | PASS | PASS |
| C33 malformed income ledger rejects Load | PASS | PASS |
| C34 native income then Flush retains one grant | PASS | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS | PASS |

### contract-persistence

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| Readiness0066 P01 new profile | PASS | PASS |
| Readiness0066 P02 existing profile | PASS | PASS |
| Readiness0066 P03 successful save and reload | PASS | PASS |
| Readiness0066 P04 failed save retains income | PASS | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS | PASS |
| Readiness0066 P06 player departure saves before reload | PASS | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS | PASS |
| Readiness0066 P10 shutdown fences pending Load | PASS | PASS |
| Readiness0066 P11 departure during held transaction | PASS | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS | PASS |
| Readiness0066 P19 active session ownership conflict | PASS | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS | PASS |

### contract-readiness

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |

### production

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| N01 income ticks stay pending before batch deadline | PASS | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS | PASS |
| N03 delayed tick uses elapsed server time | PASS | PASS |
| N04 rate change preserves both elapsed intervals | PASS | PASS |
| N05 fractional elapsed amounts carry forward | PASS | PASS |
| N06 earnings during a held worker remain separate | PASS | PASS |
| N07 lost response with applied cursor acknowledges once | PASS | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS | PASS |
| N09 backoff prevents work before its deadline | PASS | PASS |
| N10 four failed attempts stop automatic retry | PASS | PASS |
| N11 circuit resume settles retained income once | PASS | PASS |
| N12 exception before grant permits safe later retry | PASS | PASS |
| N13 external income cursor change fails closed | PASS | PASS |
| N14 six players use at most two dispatched workers | PASS | PASS |
| N15 seventh tracked profile is rejected | PASS | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS | PASS |
| N17 zero income profiles receive checkpoints | PASS | PASS |
| N18 shutdown drains income before closing profile | PASS | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS | PASS |
| N20 failed profile Close stays incomplete until retry | PASS | PASS |
| N21 profile retention requires completed cleanup | PASS | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS | PASS |
| N23 invalid rates and reversed time are rejected | PASS | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS | PASS |
| N25 gate rejects provider failures | PASS | PASS |
| N26 adapter deferral performs no store request | PASS | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS | PASS |
| N28 income reconciliation cannot create a new grant | PASS | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS | PASS |
| N31 scheduled native batch survives budget deferral | PASS | PASS |
| N32 scheduled income during held native shaped journal credit | PASS | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS | PASS |
