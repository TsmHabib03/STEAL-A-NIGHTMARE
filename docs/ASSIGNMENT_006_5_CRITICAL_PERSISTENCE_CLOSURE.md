# Assignment 006.5 — Critical Persistence Blocker Closure

## Executive verdict

**BLOCKED. Do not integrate the candidate into production or FULLMAP.**

The new isolated candidate fixes P24's acknowledgement boundary, migrates proven legacy starter-hatch receipts without reprocessing the purchase, and exposes shutdown acceptance separately from completed cleanup. The existing recovery and regression suites remain passing. The separate, explicitly revised contract suites pass twice. The original P10 and J06 assertions remain failing and are reported without changing their historical files.

Real DataStore compatibility remains unverified. Durable income changes AddIncome into a yielding write operation. Existing production income callers ignore unsuccessful returns and process all players sequentially. Their one-second schedule can exceed default request budgets. Those integration risks require work before promotion. Visible idle also remains blocked, with the conversion boundary now narrowed by source, FBX and runtime evidence.

| Suite and tested subject | Run 1 | Run 2 | Timeouts |
| --- | --- | --- | --- |
| Recovery, 006.5 plus unchanged Root negative control | 50/50 | 50/50 | 0 |
| Original persistence controls, historical I and actual Root | 36/50 | 36/50 | 0 |
| Remediated persistence, 006.5 with historical assertions | 24/25 | 24/25 | 0 |
| Historical adapter readiness, 006.5 | 7/8 | 7/8 | 0 |
| Existing 006.4 regression cases against 006.5 | 25/25 | 25/25 | 0 |
| New 006.5 boundary and lifecycle cases | 35/35 | 35/35 | 0 |
| Separate persistence contract suite | 25/25 | 25/25 | 0 |
| Separate readiness suite with a proven legacy hatch record | 8/8 | 8/8 | 0 |

There are 452 final case executions across 16 fresh Play sessions. Every pair has identical case names and outcomes. There are 420 passing executions and 32 recorded failures, all in the preserved historical or negative-control suites. There are no new failing final candidate cases outside the two explained historical checks, no unexpected case timeouts and no cleanup failures.

The requested readiness target is not presented as an unchanged historical 8/8. The separately named contract results cannot replace the original J06 result. Likewise, the pending-load shutdown case is not marked successful while its lease remains owned.

## Initial repository and safety boundary

At the read-only baseline, branch main and local HEAD were `e441725d6e684fa012004100a9b4d7e059e7833c`. The advertised origin/main matched exactly. The baseline inventory records the remote response, working tree, UTC capture time and SHA-256 values for 443 existing files.

Concurrent work already included the modified QA place, the untracked Assignment 007 visual audit and its evidence. An untracked Assignment 008 visual design document appeared during this assignment. The concurrent Assignment 007 audit document also changed after the baseline. This assignment did not edit either document. All concurrent work was left outside this assignment's staging, with before and after hashes recorded separately. No concurrent document was treated as authority to change this persistence scope.

The complete 006.4 report, root callers, isolated service, adapters and exact failing fixtures were inspected before changes. A spare Studio opened only disposable harness and FULLMAP copies. The existing economy and FULLMAP windows were left in Edit. No production source, historical test source, protected place, approved model, Blender source or FBX was edited. There was no Roblox publish, asset upload, live DataStore access or economy integration. Existing ignored scratch was retained.

The starting 006.4 candidate was rerun before correction. Its persistence subset reproduced 23/25 with P10 and P24 failing. Its readiness reproduced 7/8 with J06 failing. Both runs had zero timeouts. The [baseline captures](evidence/assignment0065-baseline-persistence.json) and [readiness capture](evidence/assignment0065-baseline-readiness.json) contain every result.

## P24 acknowledgement boundary and repair

### Root cause

006.4 AddIncome returned true after changing only the live profile and IncomeSinceCheckpoint. The next gameplay Update or Flush was the first storage boundary. An interruption before that write left storage at 100 while a previously acknowledged 13-coin grant existed only in memory. Reload therefore returned 100. Revision reconciliation could not recover an income grant that had never reached the adapter.

### Isolated correction

IncomeJournal adds a same-record cumulative watermark. CreditIncome writes IncomeLedger under the existing writer token and generation. It records Total, Applied, latest Sequence, Amount and stream identity. It does not increment the gameplay Revision.

AddIncome acknowledges only after CreditIncome returns the exact committed grant or a guarded Acquire proves its stream, sequence, amount and cumulative total. The same sequence and amount replay once. A changed amount, skipped sequence, invalid ledger or overflow fails closed. An ambiguous response is retained as PendingIncome, with no refund and no second grant. Pending income is resolved before starting another grant.

Load exposes stored Coins plus Total minus Applied. A gameplay write supplies the income cursor included in its snapshot. Update retains the current ledger and advances Applied only to that snapshot. Later income stays in the overlay. The existing gameplay revision fence, pending proposal comparison and local income counter continue to prevent duplicate application.

Close settles pending income before flushing and releasing. Successful Flush folds the snapshot into Coins once. Failed Flush leaves the ledger and visible income recoverable. A fresh volatile Mock still has no durability. The word durable here describes a successful persistent adapter contract, and does not turn Mock into persistent storage.

### Reproducible results

The unchanged P24 assertion now passes twice with the required 113 balance. No expected balance or grant amount was increased. C01–C08 exercise acknowledgement, held credit entry, ambiguous absent and committed writes, unreadable responses, yielding gameplay writes, Flush, interruption and a subsequent debit. C23 and C24 cover income exceptions and a pending grant during shutdown. C32 interrupts after storage commits but before the original caller receives its response. C33 rejects malformed watermarks. C34 exercises native-shaped response loss followed by repeated Flush. All pass twice.

These interruption tests retain the same local adapter storage while replacing the service module and administratively expiring its lease. They do not reproduce a live server crash, actual Roblox replication or backend persistence.

## J06 receipt migration

### Formats and evidence

Root CollectionService writes `Receipts[operationId] = creatureId` for its starter hatch. It also records a completed hatch, consumes the starter entitlement and inserts a bound NM001 creature. The current isolated operation API instead stores Fingerprint, Revision and Result under a stable operation ID.

Historical J06 constructs only a string `saved-result` and a 10-coin debit. It supplies no matching creature or hatch flags, then expects that string to replay as a starter hatch. That record cannot establish historical transaction identity. It continues to return ReceiptConflict with no replay transform invoked.

### Explicit migration rules

1. Keep every original operation ID. Never delete or evict receipt history.
2. Accept the known legacy string only when completed hatch flags, consumed entitlement and exactly one bound NM001 creature establish its result.
3. Convert to receipt SchemaVersion 2 with Fingerprint `HatchStarter:v1`, the same Result, MigrationRevision and a Legacy envelope retaining the original format and value.
4. MigrationRevision identifies this migration write. No historical purchase revision is invented.
5. Preserve and validate current receipts. Accept valid mixtures of current and proven legacy entries. Reject unsupported schemas, future revisions and inconsistent partial migration.
6. Commit through the existing queue and revision-fenced reconciliation path. Retry and interruption cannot reapply the hatch transform or debit.
7. Repeated migration is a no-op. A replay returns the saved result. A different fingerprint fails closed.

The separately generated ContractReadiness J06 seeds the exact hatch state needed to prove the legacy format, then requires a successful replay with its transform uncalled. It passes twice. The original fixture remains unchanged on disk and its failure remains in the historical readiness evidence.

C09–C16 cover migration, repeat attempts, mixed formats, interrupted commit, reload, malformed legacy data, ambiguous formats and incorrect fingerprints. C25–C28 cover absent migration writes, repeated loading and invalid current or migrated receipts. All pass twice. Existing receipt capacity and replay regressions also remain passing. The 64-entry limit remains fail-closed, with no eviction. A long-lived receipt retention policy remains a future capacity requirement.

## P10 shutdown contract

Shutdown's first return means completed cleanup. It does not mean that the request was merely accepted. The third return and GetShutdownStatus expose Accepted, Completed, State and Reason.

| State | Observable meaning |
| --- | --- |
| Open | No shutdown request accepted |
| CleanupPending | Accepted, with an active cleanup attempt or pending tracked operation |
| Completed | Tracked profiles, loads and acquisitions drained successfully |
| CleanupFailed | An attempted save or release failed and can be retried |
| Incomplete | Queue ownership prevented completion or a waiting deadline expired |

Pending acquisitions are fenced before cleanup. A late Load cannot publish a writable profile. The same acquisition identity is retained until its final Acquire returns and Release can safely retire it. An owned lease cannot be declared released while its Acquire is still held.

Shutdown can yield during a save. Concurrent callers can inspect status and receive a pending result. AwaitShutdown starts the drain in a background task, so a yielding adapter cannot hold the waiting caller past its deadline. Timeout does not cancel a write already in flight. Its eventual completion remains observable, and repeated completed shutdowns are idempotent.

During final review, AwaitShutdown initially called the drain directly, which could bypass its deadline when the first adapter call yielded. That was corrected before the final recorded composition. C35 holds the save callback, requires an immediate incomplete timeout, releases the barrier and then requires completed cleanup and lease release. Its first development fixture mistakenly left the barrier released. That fixture was corrected to hold the save, with the timeout assertions retained. Both final C35 runs pass.

The unchanged historical P10 still expects immediate true while Acquire is held. It fails twice, as it must under completed-cleanup semantics. Separate ContractPersistence P10 requires a pending result, rejected late Load, successful bounded wait and no remaining lease. It passes twice. C17–C22, C24, C29–C31 and C35 cover no work, pending Load, pending save, failed save, repeat calls, concurrent shutdown, completed retry, invalid timeout, waiting timeout and failed cancelled-load cleanup.

## Adapter compatibility and production caller review

The native-shaped adapter uses the actual isolated DataStoreAdapter callback implementation with injected Store and clock dependencies. The volatile Mock delegates to that callback implementation. Tests cover lazy initialization, nested Writer ownership, revision conflicts, expired and released writers, callback replay, metadata and user-ID retention, response loss, retry-safe release, load, debit, journal credit, Flush, errors and shutdown. Existing R01–R25 remain 25/25 in both runs.

CreditIncome uses the same ownership guard and metadata preservation as the other writes. It rejects a released or expired writer. Income does not extend the lease. Existing checkpoint and lease scheduling therefore remain required.

No call was made to real DataStoreService. FakeStore does not prove backend latency, throttling, cross-server exclusion, shutdown behavior, eventual completion after lost responses, uploaded identity permissions or actual UpdateAsync delivery. The returned-call completion assumption still needs an authorized backend acceptance environment. Native-shaped local success is not reported as real DataStore compatibility.

Production CollectionService calls AddIncome once per second in a single sequential player loop, ignores its return value and sends a snapshot afterward. Simply replacing ProfileService would introduce network yielding, longer effective ticks, ignored unsuccessful acknowledgements and potential loss of intended unacknowledged earnings. No such replacement was made.

The [current official limits page](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits) states default standard server writes of 60 + 40 times player count per minute, with UpdateAsync consuming read and write budgets. Six earning players would require 360 income writes per minute against a default server write budget of 300, before gameplay writes, checkpoints or retries. This is a calculated risk from the documented defaults, not an observed throttle test. Experience-level limits and per-key throughput also apply. Local storage tests do not exercise these limits.

Any integration must coordinate accrual using elapsed time, acknowledged batches, pending-grant retries, budget headroom and bounded shutdown. It must preserve the stronger acknowledgement guarantee. A false AddIncome response cannot be treated as proof that storage did not change.

## Harness architecture and reproduction

The [harness instructions](../tests/persistence-closure/README.md) describe build, fresh Play setup, groups, pagination and deadlines. BuildHarness composes a new unpublished local place from historical sources plus the new isolated modules. It does not rewrite historical fixtures. Generated contract suites have distinct names and input hashes.

JournalBarrierAdapter provides method-specific entry and release barriers, epoch cancellation and recorded outcomes. CommitThenHold places an explicit barrier after the side effect and before the response. FakeStore exercises the adapter callback contract with a virtual clock and injected response loss. SessionFixture owns cloned service modules, synthetic players, workers and cleanup.

Every case is bounded to eight seconds and teardown to three. Polling is paginated to at most five cases. Commands start asynchronous runners and return before controlled waits. Test ordering comes from barriers rather than elapsed sleeps. The animation probe uses the actual clip duration to sample a complete loop.

The final tested composition is `scratch/assignment0065-1dfaf0bf1ff74537a02975a5e56c0db8/final-verified`. Its [input manifest](evidence/assignment0065-runtime-inputs.json) pins source and generated Lua. Raw captures, earlier development runs and local synthetic-lease aliases remain in ignored scratch. Published evidence consistently aliases 538 synthetic lease GUIDs and preserves their equality relationships. No production credentials were involved.

PrepareEvidence validates all 18 baseline and final captures, every page, case counts, pass/failure totals, matching repeated outcomes and tested input hashes. Explicit Targeted contains only 29 cases. The complete 50-case recovery run omits that argument. An initial verification attempt requested Targeted explicitly and was rejected by the evidence collector for its 29-case count. The final full recovery runs used the correct invocation.

## Tucklet idle investigation

The approved Blender source and exported FBX were inspected in a disposable Blender process without saving. Both contain the Root, Puff, Corner_L, Corner_R and Carry rig names, with an armature modifier on the mesh and corresponding vertex groups.

The approved source action is not static. Puff scale rises from 1, 1, 1 to approximately 1.017, 1.042, 1.019. The exported FBX retains approximately 1.01574, 1.04179, 1.01791 scale peaks. Location and rotation channels inspected for this breathing motion remain unchanged. The [source and FBX evidence](evidence/assignment0065-approved-animation.json) records curves and sampled pose values.

The existing Roblox saved sequence contains 97 keyframes over about four seconds. Its saved pose transforms are effectively constant, with maximum Puff delta approximately 3.55e-15 and zero for the other targets. Its target names all exist on the approved imported model. The Blender and FBX scale motion is present before the saved Roblox clip, narrowing the loss to the intervening animation conversion/import boundary. The exact importer step that discarded it was not reproduced, so no more specific cause is claimed.

In a fresh disposable FULLMAP copy, the existing client hatched the starter using its normal 100 coins and placed it on slot 1. No currency was injected. The placed display had a zero-stud pedestal gap and bounds about 4.98 by 3.01 by 3.407 studs. Its Animator existed and had zero playing tracks. No embedded Animation object provided an uploaded idle reference.

The standalone [IdleProbe](../tests/persistence-closure/IdleProbe.lua) cloned the approved template onto the second pedestal and registered only the existing saved local sequence. The mesh was anchored, non-colliding and contained the expected bone hierarchy. Local loading succeeded. The diagnostic track was playing, looping and explicitly set to Idle priority, with length about four seconds. Across 250 heartbeat samples over 4.26 seconds, every measured Bone.Transform maximum delta was zero.

The saved sequence itself has Action priority and Loop true. The probe's Idle override was transient and never saved to an approved source or production place. There were no competing tracks in the inspected display or probe. Anchoring the mesh is not evidence that a valid skinned-bone animation cannot run. Here, loading succeeded and the clip contained no meaningful transform motion.

The [runtime evidence](evidence/assignment0065-idle-runtime.json) records real hatch and placement responses, configuration, saved pose deltas and playback. The probe was stopped and removed, then Play ended. The disposable copy matched the protected FULLMAP after the test.

Visible idle remains BLOCKED. Preserve the approved design and breathing intent. An asset-specific task must test a supported conversion that retains this deformation, validate visible motion on the existing rig, and add an authorized runtime startup path with Idle priority and looping. Upload or publication would require explicit authorization. No arbitrary oscillation, replacement motion, asset regeneration or upload occurred. Published animation permission, client replication and mobile appearance remain unverified.

## Modified isolated files

| Path | Purpose |
| --- | --- |
| Assignment006-Isolated/Closure0065/src/server/ProfileService.lua | Durable acknowledgement, receipt migration orchestration and explicit shutdown completion |
| Assignment006-Isolated/Closure0065/src/server/IncomeJournal.lua | Same-record income watermark and idempotent credit rules |
| Assignment006-Isolated/Closure0065/src/server/ReceiptMigration.lua | Proven legacy hatch migration and current receipt validation |
| Assignment006-Isolated/Closure0065/src/server/DataStoreAdapter.lua | Income credit and snapshot-aware Update, retaining 006.4 writer and metadata guards |
| Assignment006-Isolated/Closure0065/src/server/MockPersistence.lua | Separate volatile callback-based mock copied from 006.4 |
| Assignment006-Isolated/Closure0065/ADAPTER_CONTRACT.md | Candidate API, storage and integration boundary |
| tests/persistence-closure/ | Separate harness, barriers, fake store, 35 cases, read-only animation inspector, runtime probe and evidence verification |
| docs/evidence/assignment0065-*.json | Baselines, complete results, tested inputs, animation evidence and preservation verification |
| README.md and docs/DECISION_LOG.md | Current blocked status and authorized phase record |

No historical isolated implementation was overwritten. All test controls remain outside production modules and root Rojo ownership.

## Remaining blockers and integration recommendation

1. Historical P10 and J06 remain exact, reproducible failures. Their separate contract suites document the defensible behavior and do not convert the originals into passes. A future acceptance review must explicitly adopt those contracts before claiming full closure.
2. Production income scheduling and callers are incompatible with a naive synchronous durable-income replacement. Add acknowledged batching, elapsed-time accounting, pending retry handling and request-budget tests before promotion.
3. Real backend persistence, throttling, lease competition, interruption, retry ordering and bounded shutdown have not been tested. No live DataStore access was authorized or used.
4. Receipt capacity remains 64 with safe rejection rather than eviction. Long-lived retention and migration policy need capacity planning before broader transaction use.
5. Older writer versions can discard IncomeLedger and newer receipt metadata. A mixed-version rollout or automatic downgrade would be unsafe.
6. Visible idle conversion, runtime startup, published asset permissions and multi-client presentation remain unverified or blocked.

Keep root, FULLMAP and protected economy backups unchanged. Recommended next assignment is a controlled integration design and acceptance review for durable income batching, caller and shutdown changes, revised P10/J06 acceptance, and an explicitly authorized isolated backend test environment. Handle supported breathing-motion conversion and playback as a separate asset workstream.

Proposed eventual production changes would include ProfileService, DataStoreAdapter, MockPersistence, the new IncomeJournal and ReceiptMigration modules, CollectionService's income and hatch callers, and the server shutdown orchestrator. StorageConfig and deployment compatibility must be reviewed together. Do not promote the five persistence modules independently.

Rollback for this assignment is simply to keep its candidate unreferenced. No live schema or root ownership changed. A future stateful rollout must fence old writers, drain pending income and retain a compatible schema before any code rollback. Restoring an older writer against newer records is not a safe rollback procedure.

## SHA-256 verification and delivery

The [baseline inventory](evidence/assignment0065-baseline.json) and [final verification](evidence/assignment0065-verification.json) record file-level SHA-256 checks. All 443 baseline files are accounted for, with only README and the decision log intentionally changed. Production, historical source, protected places and approved assets retain their baseline hashes. The QA place also matches its baseline. Concurrent audit changes are recorded separately and remain excluded. The verification also compares rebuilt generated Lua with tested inputs, parses evidence JSON, checks document links and verifies secret scanning and whitespace.

The commit contains only scoped assignment files and the two documentation updates. Concurrent QA, visual audit, evidence and visual design work are excluded. The ordinary main push is authorized by this assignment. Its resulting commit and advertised origin/main equality are verified after the commit and reported in the completion message. No force push or history rewrite is used.


| Preserved file | SHA-256 |
| --- | --- |
| Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| backups/assignment007-20261229/Economy-0061-Isolated.rbxl | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |
| src/server/DataStoreAdapter.lua | `1AE9D978E21BC13928F67DC86951ED753AE5FD69D39A222839BD1988398279A8` |
| src/server/MockPersistence.lua | `1C7C7A8DA69C97673499FB3AC8A497F6D043DB0565AD2850CE376D24932D2E0E` |
| src/server/ProfileService.lua | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |

## Complete final case results

The following tables are generated from validated paginated tool captures. Historical failures and negative controls are retained. Each pair was executed in separate fresh Play sessions.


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
| Closure0065 P01 new profile | PASS | PASS |
| Closure0065 P02 existing profile | PASS | PASS |
| Closure0065 P03 successful save and reload | PASS | PASS |
| Closure0065 P04 failed save retains income | PASS | PASS |
| Closure0065 P05 retry after failed save and reload | PASS | PASS |
| Closure0065 P06 player departure saves before reload | PASS | PASS |
| Closure0065 P07 departure failure then successful retry | PASS | PASS |
| Closure0065 P08 shutdown saves loaded profiles | PASS | PASS |
| Closure0065 P09 shutdown rejects later Load | PASS | PASS |
| Closure0065 P10 shutdown fences pending Load | FAIL | FAIL |
| Closure0065 P11 departure during held transaction | PASS | PASS |
| Closure0065 P12 interrupted committed transaction reloads | PASS | PASS |
| Closure0065 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Closure0065 P14 duplicate receipt after reload | PASS | PASS |
| Closure0065 P15 receipt after later revision and reload | PASS | PASS |
| Closure0065 P16 receipt fingerprint mismatch | PASS | PASS |
| Closure0065 P17 conflicting revision fences stale write | PASS | PASS |
| Closure0065 P18 concurrent players remain independent | PASS | PASS |
| Closure0065 P19 active session ownership conflict | PASS | PASS |
| Closure0065 P20 stale writer after explicit handoff | PASS | PASS |
| Closure0065 P21 failed Flush with concurrent income | PASS | PASS |
| Closure0065 P22 repeated Flush and income are conserved | PASS | PASS |
| Closure0065 P23 successful 100 coin debit | PASS | PASS |
| Closure0065 P24 acknowledged income survives interruption | PASS | PASS |
| Closure0065 P25 boundary fresh mock has no durability | PASS | PASS |

### historical-readiness

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| J01 isolated 006.5 Mock supports 006.5 service debit and Flush | PASS | PASS |
| J02 006.5 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL |
| J07 isolated 006.5 Mock rejects Update after Release | PASS | PASS |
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
| Closure0065 P01 new profile | PASS | PASS |
| Closure0065 P02 existing profile | PASS | PASS |
| Closure0065 P03 successful save and reload | PASS | PASS |
| Closure0065 P04 failed save retains income | PASS | PASS |
| Closure0065 P05 retry after failed save and reload | PASS | PASS |
| Closure0065 P06 player departure saves before reload | PASS | PASS |
| Closure0065 P07 departure failure then successful retry | PASS | PASS |
| Closure0065 P08 shutdown saves loaded profiles | PASS | PASS |
| Closure0065 P09 shutdown rejects later Load | PASS | PASS |
| Closure0065 P10 shutdown fences pending Load | PASS | PASS |
| Closure0065 P11 departure during held transaction | PASS | PASS |
| Closure0065 P12 interrupted committed transaction reloads | PASS | PASS |
| Closure0065 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Closure0065 P14 duplicate receipt after reload | PASS | PASS |
| Closure0065 P15 receipt after later revision and reload | PASS | PASS |
| Closure0065 P16 receipt fingerprint mismatch | PASS | PASS |
| Closure0065 P17 conflicting revision fences stale write | PASS | PASS |
| Closure0065 P18 concurrent players remain independent | PASS | PASS |
| Closure0065 P19 active session ownership conflict | PASS | PASS |
| Closure0065 P20 stale writer after explicit handoff | PASS | PASS |
| Closure0065 P21 failed Flush with concurrent income | PASS | PASS |
| Closure0065 P22 repeated Flush and income are conserved | PASS | PASS |
| Closure0065 P23 successful 100 coin debit | PASS | PASS |
| Closure0065 P24 acknowledged income survives interruption | PASS | PASS |
| Closure0065 P25 boundary fresh mock has no durability | PASS | PASS |

### contract-readiness

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| J01 isolated 006.5 Mock supports 006.5 service debit and Flush | PASS | PASS |
| J02 006.5 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS | PASS |
| J07 isolated 006.5 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |
