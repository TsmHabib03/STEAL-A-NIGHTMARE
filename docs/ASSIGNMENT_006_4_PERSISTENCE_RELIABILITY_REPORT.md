# Assignment 006.4 — Persistence reliability remediation and adapter compatibility

## Executive verdict

**BLOCKED. Do not integrate the isolated candidate.**

Starting branch was `main` at `2386167ed2aed6fec83b5c945aea2f470024f6c3`, matching advertised `origin/main`. This assignment adds a disposable, unpromoted correction under `Assignment006-Isolated/Reliability0064`. Production persistence, the root Rojo tree, historical repair subjects and protected places remain unchanged.

Every final group was executed twice from a fresh Studio Play session using the same `final-drained` harness build. Results matched by case name and status. There were **zero test timeouts**. The original acceptance targets have not been achieved.

| Group and actual subject | Run 1 | Run 2 | Failed cases |
| --- | --- | --- | --- |
| Recovery, remediated candidate plus unchanged root negative controls | 50/50 | 50/50 | None |
| Original persistence, unchanged I Candidate plus actual Root | 36/50 | 36/50 | Candidate P10/P24 and 12 Root cases |
| Adapter readiness, remediated service and isolated adapters | 7/8 | 7/8 | J06 |
| Original persistence assertions applied to remediated candidate | 23/25 | 23/25 | P10/P24 |
| New lifecycle, queue and native-shaped adapter cases | 25/25 | 25/25 | None |

The 50-case recovery result includes the historical negative controls. It does not mean every root defect is repaired. The 36/50 original persistence result deliberately retains its original I/root subjects. The additional 23/25 result identifies the new candidate explicitly. No historical assertion was weakened or relabeled as a pass.

## Scope and evidence

The owner authorized isolated corrections, local Studio testing, investigation of the existing idle and an ordinary commit/push to the existing repository. No DataStore was activated or accessed, no Roblox place was published, no animation or model was generated or uploaded, and no protected snapshot was replaced.

The main records are the [baseline inventory](evidence/assignment0064-baseline.json), [tested input manifest](evidence/assignment0064-runtime-inputs.json), [SHA and validation record](evidence/assignment0064-verification.json), [idle probe](evidence/assignment0064-idle-probe.json) and the twelve baseline/final suite JSON files under `docs/evidence/assignment0064-*.json`. Every case result appears in the appendix. Suite records preserve failures, adapter calls, proposals, persisted snapshots, notes and teardown diagnostics.

Raw tool captures and disposable places remain under `scratch/assignment0064-c1b918e6b68d43318763414e5aa208b8`. JSON evidence aliases synthetic writer GUIDs consistently as `TEST_LEASE_####` across every suite. This retains equality and inequality relationships without publishing credential-shaped strings. These aliases were never runtime credentials.

## Investigation and root causes

### Lifecycle and acknowledgement

I Candidate P10 allowed an acquisition that started before Shutdown to publish a writable profile afterward. Its `acquiring` table held only a boolean. Shutdown inspected loaded profiles and could return true before a held Acquire completed.

The candidate now retains the exact token and generation for every pending acquisition. Close and Shutdown mark that identity cancelled. A late Acquire response is checked against identity, cancellation and global closing state before profile publication. If it acquired ownership, Release must complete before the identity is retired. Exceptions and ambiguous Release results retain cleanup work for a later Close/Shutdown. Retrying Shutdown includes both loaded profiles and pending acquisitions.

Original P10 still fails because it asserts that Shutdown succeeds immediately while Acquire remains held. The candidate returns `false, "PendingLoads"` until the barrier is released and cleanup is confirmed. J05 and new R07/R10/R11/R14/R15 verify fencing, bounded waiting, cleanup and repeated Shutdown. This is a documented acceptance-contract disagreement. It has not been hidden by editing P10.

P24 is a separate durability failure. `AddIncome` increments live `Coins`, `IncomeTotal` and Dirty state, then acknowledges before a persistence write. Losing that process before Flush loses the accepted 13 coins. Reload returns 100 instead of 113. A new mock instance also intentionally has no durability. The local shared-store interruption test is stronger than that mock reset boundary and still fails.

No local queue change can make an unwritten acknowledgement survive process loss. An approved design must establish when income becomes durable, how acknowledgements relate to that boundary, and how repeated income events are identified. This assignment preserves the failing assertion and makes no durability claim.

### Queue, commit and Flush

The I implementation already wraps queued mutations in protected execution and releases `Busy` after an exception. Its revision/receipt reconciliation also accounts for prior committed revisions. These corrections were retained in the new candidate. The original production service still has the old behavior and remains outside integration scope.

Flush and commit use a saved gameplay snapshot and an `IncomeTotal` watermark. A confirmed write advances the committed base once, then reapplies income earned after its snapshot. A definite failed write restores the committed base and reapplies all income since that base. Ambiguous writes preserve Pending state until Acquire establishes either the stored receipt/revision or confirmed absence. Income is not merged into a write whose outcome remains unresolved.

The regression proves these local accounting cases under the deterministic adapter, including a 100-coin debit, income while commit yields, successful/failed/repeated Flush, failed Flush with concurrent income, ambiguous results after previous writes, receipt replay and subsequent success. It does not prove crash durability, backend availability or behavior after an indefinitely nonreturning adapter call. Lua exceptions that return through protected execution release queue ownership. External coroutine destruction can bypass ordinary cleanup and is not a production recovery guarantee.

### Adapter incompatibilities

The earlier service compared gameplay records after removing only the nested `Writer`. The production DataStoreAdapter returned additional root-level writer fields. That made a committed gameplay record appear different from its proposal. The real Mock and DataStoreAdapter also disagreed on writer shape and post-release behavior.

The isolated adapters now use one nested ownership envelope. Acquire and Update return the authoritative resulting record with nested Writer. The service strips Writer before gameplay comparison and before exposing live profile data. The DataStore adapter accepts a root-level legacy writer on input, writes the nested form and removes old root ownership fields.

Release marks the same writer `Released` with an expired lease. Repeating Release with that exact token and generation confirms success. Update rejects released ownership. A fresh server token may acquire released ownership. An old Release after another writer acquires returns Conflict and cannot release the new owner. This avoids treating one server's generation counter as a global counter.

Each UpdateAsync callback recomputes its conditional checks on every invocation, operates without yielding and returns preserved user IDs and metadata with the new record. Service reconciliation validates returned ownership, revision and gameplay. Release callbacks check the retained owner marker before confirming cleanup. A commit followed by a thrown response remains Unknown and can be reconciled safely. API retry behavior is modeled locally without calling DataStoreService.

### Every reproduced failure

The baseline reproduced 36/50 persistence and 1/8 adapter readiness, both with zero timeouts. There are 21 baseline failures in total. The table distinguishes corrections in the new candidate from unchanged production defects.

The I persistence failures originate in `Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua`. Every Root persistence failure originates in `src/server/ProfileService.lua`. J02 involves that I service and `src/server/DataStoreAdapter.lua`. J03/J04/J08 concern that DataStoreAdapter. J05 concerns the I service. J06 concerns its receipt API and the legacy strings written by `src/server/CollectionService.lua`. J07 concerns `src/server/MockPersistence.lua`. Corrections are confined to the corresponding new Reliability0064 modules listed below.

| Failure | Expected and observed baseline | Source cause and correction | Final regression |
| --- | --- | --- | --- |
| I P10 | No writable late Load, but writable Load completed after Shutdown=true | I acquisition was absent from shutdown accounting. New identity/cancellation fencing and retained cleanup | J05/R07/R10/R11/R14/R15 pass. Original P10 still rejects PendingLoads |
| I P24 | Accepted income reloads as 113, got 100 | AddIncome acknowledges memory before durable write. Unresolved | Remediated P24 fails identically |
| Root P04 | Failed save retains 113, got 100 | Root rollback discards uncommitted income. I watermark rollback retained in new candidate | Remediated P04 passes |
| Root P05 | Retry/reload retains 113, got 100 | Same failed-write rollback and missing dirty income | Remediated P05 passes |
| Root P09 | Post-shutdown Load rejected, but accepted | Root acquisition lacks global closing fence | Remediated P09 passes |
| Root P10 | Late Load rejected, but accepted | Root has the pending-acquisition shutdown race | Fencing passes targeted tests. Original P10 contract remains unresolved |
| Root P11 | Departure/held commit leaves 97, got 107 | Root commit accounting reapplies income already represented by its snapshot | Remediated P11 passes |
| Root P14 | Durable receipt replay accepted, got UnexpectedReplay | Root Mutate does not implement structured operation replay | Remediated P14 passes |
| Root P15 | Receipt replay after later revision accepted, got UnexpectedReplay | Same missing durable receipt handling | Remediated P15 passes |
| Root P16 | Fingerprint mismatch returns ReceiptConflict, got UnexpectedTransform | Root invokes transform before structured replay verification | Remediated P16 passes |
| Root P18 | Player A independent balance 90, got 100 | Root confirmed commit restores the wrong live base, independently of the other player | Remediated P18 passes |
| Root P21 | Failed yielding Flush retains 113, got 100 | Root rollback erases income since committed snapshot | Remediated P21 passes |
| Root P23 | Successful debit leaves live/stored 0, got live 100/stored 0 | Root reapplies the debit delta as income during confirmation | Remediated P23 and R01 pass |
| Root P24 | Accepted income reloads as 113, got 100 | Acknowledged income has not been written | Remediated P24 remains blocked |
| J02 | Confirmed native-shaped debit accepted, got Conflict with live 100/stored 0 | Root writer fields caused gameplay mismatch and failed ownership reconciliation despite stored debit | Nested envelope and canonical gameplay comparison. J02/R16/R18 pass |
| J03 | Release retry confirms prior success, but remained Unknown | Release removed its own identifying proof | Retained released-owner marker. J03/R20 pass |
| J04 | Fresh server acquires released record, got Conflict | Stored prior generation was treated as a cross-server ordering barrier | Token-specific generation and released ownership. J04/R21/R22 pass |
| J05 | Late Load remains unwritable, but writable | Pending acquisition was outside Shutdown | Cancelled identity and late Release. J05/R07/R10 pass |
| J06 | Legacy string receipt replays, got ReceiptConflict | A string proves presence but contains no fingerprint or complete structured outcome | Safely rejected. Migration remains unresolved and R25 verifies rejection of an unproven fingerprint |
| J07 | Update after Release rejected, but committed | Production Mock did not enforce released writer ownership | Isolated ownership enforcement. J07/R20 pass |
| J08 | User IDs and metadata retained, but absent | Production callbacks returned only the updated value | Three callback return values preserved on every branch. J08/R08/R23 pass |

J01 already passed with the production Mock and remains passing with the explicitly labeled isolated Mock. Baseline failure count is 14 persistence plus seven readiness. J06 was already failing and remains blocked.

### Harness execution and teardown

The harness starts workers asynchronously and returns from the Studio command immediately. Polling reads bounded pages of five cases. Tests synchronize using named adapter barriers or observable job completion. Each case has an eight-second deadline and three-second cleanup deadline. Acquire/Update/Release calls, barrier state, live sessions and stored revisions appear in diagnostics.

A development attempt initially omitted Load in new test setup, producing eight NotReady/setup failures. After correcting setup, 7/8 passed and the remaining failure was an incorrect expectation that a definite absent commit returns Unknown. The actual Conflict result was inspected against the confirmed-absence path, and the new case was corrected before final recording. The final 25 new cases then passed.

The first recorded composition had an additional teardown message after P10's early failure. Cancelling the adapter advanced its epoch, but immediately cancelling the worker coroutine skipped the adapter's active-count unwind. The new fixture now cancels barriers, waits for active operations to drain under a two-second bound, then cancels residual workers. It no longer calls destructive reset while a callback owns active state. Both complete sets of final tests were rerun after that fixture change. Earlier raw captures remain in `raw-evidence/pre-drain`.

One Studio stop/start transition reported Game Started while the server was still unavailable in Edit mode. No suite result was accepted from that attempt. Execution now confirms Edit after stop and Play/Server availability after start. Retrying the state transition succeeded. This was command execution state, separate from an accounting failure or a test timeout.

## Files added and exact correction scope

| File or directory | Purpose |
| --- | --- |
| `Assignment006-Isolated/Reliability0064/src/server/ProfileService.lua` | Copy of I plus acquisition identity, cancellation, cleanup retention and honest shutdown completion |
| `Assignment006-Isolated/Reliability0064/src/server/DataStoreAdapter.lua` | Lazy native-shaped adapter with nested/legacy envelope normalization, release confirmation, callback replay safety, preserved metadata and an injected local-store seam |
| `Assignment006-Isolated/Reliability0064/src/server/MockPersistence.lua` | Volatile mock with the same nested Writer and released-owner contract |
| `Assignment006-Isolated/Reliability0064/ADAPTER_CONTRACT.md` | Explicit ownership, response, lifecycle and acknowledgement boundaries |
| `tests/persistence-reliability/BuildHarness.ps1` | Builds a new disposable harness with historical subjects retained and new subjects labeled |
| `tests/persistence-reliability/FakeStore.lua` | Local UpdateAsync model with repeated callbacks, controlled clock, metadata and response-interruption injection |
| `tests/persistence-reliability/SessionFixture.lua` | Barrier-driven session composition and bounded cancellation/drain teardown |
| `tests/persistence-reliability/Reliability_Test.lua` | Twenty-five new cases. No client RemoteFunctions used for persistence tests |
| `tests/persistence-reliability/PrepareEvidence.py` | Verifies complete pagination and repeated results, preserves case diagnostics and aliases synthetic identities |
| `tests/persistence-reliability/VerifyWorkspace.py` | Verifies baseline preservation, tested inputs, evidence, links, secrets and final scope |
| `tests/persistence-reliability/README.md` | Reproducible commands and subject boundaries |
| `README.md`, `docs/DECISION_LOG.md`, this report and `docs/evidence/assignment0064-*` | Status, decisions and verification records |

All fault controls, test configuration, barriers and injected store behavior live in the test tree or generated scratch composition. The isolated adapter's optional dependencies make local contract testing possible without touching production source or connecting a cloud store. Root StorageConfig still selects Mock. The root Rojo configuration does not reference Reliability0064.

## Reproducible procedure

1. Preserve current work and read the manifest and [harness README](../tests/persistence-reliability/README.md). Build into a new directory using `tests/persistence-reliability/BuildHarness.ps1 -OutputRoot scratch/<new-id>`.
2. Open only the generated local Harness in a spare Studio. Leave FULLMAP, the owner economy session and the active QA copy untouched. Confirm the exact Studio instance and that no Rojo connection owns the disposable tree.
3. Start fresh Play, confirm Server availability and run `require(game.ServerStorage.UnitTest.RunUnitTest).start()`. It returns immediately. Poll with `.poll()` and collect `.poll(offset, 5)` for every page after Complete.
4. Stop and confirm Edit. Start fresh Play and confirm Server availability for each of `Persistence`, `Review`, `RemediatedPersistence` and `Reliability`, passed as the second argument to `.start(nil, group)`.
5. Repeat all five groups from new Play sessions. The named groups respectively contain 50, 8, 25 and 25 cases. The default group contains 50 recovery cases.
6. Save complete raw JSON tool responses locally. Use PrepareEvidence with the output parent and composition name. Compare tested-input SHA values before interpreting results. The final recorded composition is `final-drained`.
7. Run VerifyWorkspace and the repository inspector unit tests with the existing local lz4/zstandard dependency directory. Run root Rojo build, JSON/link/whitespace validation and the existing gitleaks configuration. Stage only this assignment's exact scope.

The raw tool command deadline is ten seconds. Tests can yield inside their worker tasks without holding a Studio command open. A native-shaped FakeStore models callback retry and storage interruptions. It is not a cloud emulator and does not prove real transport, service budgets or backend guarantees.

## Existing idle and approved asset investigation

Only a byte-identical disposable copy of FULLMAP was opened for the idle investigation. No animation was regenerated. No asset was uploaded. The source FULLMAP and economy backups were never opened for editing or saved.

The saved scene contains `ServerStorage.RBX_ANIMSAVES.NM001_Tucklet_v003.NM001_Tucklet_v003.001`, a 97-keyframe looping sequence from 0 to approximately four seconds. Every Root, Carry, Corner_L and Corner_R pose has identical CFrame components across frames. Puff's largest component variation is only `3.552713678800501e-15`, numerical noise. The existing Blender source keys Puff scale, while the saved Roblox Pose CFrames contain no corresponding visible motion. The exact export/conversion step that discarded meaningful motion has not been independently reproduced.

The approved template uses mesh `73096187330320` and texture `107858757891066`. Its inspected bones are Root, Puff, Corner_L, Corner_R and Carry. Local registration of the existing sequence on a template clone successfully produced a playing, looping track with length approximately four seconds. This establishes local loading and playback only. It does not establish visible idle motion, published asset permission or replication of an uploaded animation.

The actual client hatched and placed a Tucklet in the disposable scene. Server inspection of `Workspace.Displayed_C00000001_12314797418` found no playing animation tracks. The display and local probe both measured a zero-stud gap between model bounds and the pedestal top, with bounds approximately 4.98 × 3.01 × 3.407 studs. The local probe stayed active while the actual display had no track. No side-by-side appearance or mobile animation acceptance is claimed from these numeric checks.

The probe had one playing track and the actual display had none, so no competing animation track was observed in this check. Uploaded idle animation references and their permission/replication behavior remain unverified.

**Idle remains BLOCKED.** The saved clip is effectively static, and the actual display does not start a track. Loading a static saved sequence would not satisfy visible motion. The next asset-specific assignment needs an approved motion/export plan and explicit upload authorization if a new animation asset is required. No substitute asset or procedural motion was introduced here.

## Invariants, remaining blockers and recommendation

The final deterministic runs preserve queue recovery after returned exceptions, exactly-once application of confirmed receipts/revisions, reconciliation after previous successful revisions, snapshot-relative income accounting, independent players and ownership fencing. Pending outcomes are kept unresolved until storage evidence resolves them. Failed operations do not partially grant a creature or charge currency in these tests.

The following work remains before integration.

1. **Durable income acknowledgement.** P24 still loses accepted income on interruption. Define a durable event/write acknowledgement boundary and deduplication across reloads. The current asynchronous AddIncome contract cannot promise that durability.
2. **Lifecycle acceptance.** Resolve P10's immediate-success expectation against a held Acquire. The candidate truthfully reports PendingLoads and fences publication. A later retry completes cleanup. No synchronous success is fabricated.
3. **Legacy receipt migration.** J06 still rejects a string receipt. Define how existing hatch-specific strings establish operation identity, fingerprint, result and committed revision. A generic string cannot prove an arbitrary structured operation. No blind replay or transform rerun was added.
4. **Receipt lifecycle and capacity.** Structured receipts are retained and fail closed at 64 entries, as tested by the unchanged recovery cases. There is no approved eviction or archival policy. This avoids deliberate duplicate execution at the cost of eventual refusal. Legacy/manual transform-written receipts and malformed historical data need a dedicated schema/migration review.
5. **Real adapter validation.** No real DataStore was contacted. Budgets, throttling, network outages, UpdateAsync service retry behavior, record size, serialization constraints, real multi-server leases and metadata permissions remain unverified. A lease is not renewed by an independent heartbeat in this candidate.
6. **Bounded execution.** Tests and Close/Shutdown queue waits are bounded. A genuinely nonreturning backend call cannot be forcibly made safe by these local deadlines. Cleanup remains pending until a response or ownership evidence is available.
7. **Production compatibility.** Root callers, legacy hatch retry code, persistence schema and bind-to-close orchestration must adopt an approved contract together in a future authorized integration. Root's 12 persistence failures remain reproducible because production was preserved.
8. **Visible idle.** Existing clip and startup behavior do not satisfy motion acceptance. Follow the asset-specific gate above.

Recommended next repair work is a narrowly scoped contract decision and implementation for durable income acknowledgement and legacy hatch receipt migration, accompanied by an agreed pending-acquisition shutdown test. Keep this candidate unpromoted until those failures and the resulting regressions pass. Review adapter integration separately from the asset idle work. No automatic economy integration is recommended.

## Verification, preservation and delivery

SHA-256 verification covers disk files. Unsaved owner Studio changes and real backend data are outside that check. The [verification JSON](evidence/assignment0064-verification.json) lists every baseline file, tested input and scoped source hash.

| Isolated source | SHA-256 |
| --- | --- |
| DataStoreAdapter.lua | `0B16B6C37A3A441FA53402E6EFE49FDFA44D818D4B932E8D41A59C504D29A0EA` |
| MockPersistence.lua | `587006CAC68A0E936D6AAA0A69600FBF7ABD18410FD948E836EDC99A29B12A5C` |
| ProfileService.lua | `B7E396988EEB5E5F9E0E4C55E68DF733DF1E0A9089B41F2AD9CB540E5E987F47` |

| Protected file | Preserved SHA-256 |
| --- | --- |
| `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| `backups/assignment007-20261229/Economy-0061-Isolated.rbxl` | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| `backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl` | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |

The 415-file baseline remained byte-identical before this assignment's README and decision-log updates. Those two documentation files are the only pre-existing tracked files changed for this assignment. Protected FULLMAP, both economy backups, root source, historical test subjects and historical evidence match baseline. The existing ignored `scratch/assignment0071` remains present.

The QA place and Assignment 007 audit/captures are excluded from staging. The concurrent audit document changed from its initial hash during this assignment. Its contents were not edited by this task and are preserved. The verification record reports its current hash separately instead of attributing it to this assignment.

Local checks include root Rojo build, final harness build, complete twice-run evidence validation, six inspector unit tests, JSON parsing, documentation links, whitespace and existing-config gitleaks scanning. The first inspector invocation used the global Python without lz4 and failed to import. Repeating with the already available `scratch/assignment0071/python` dependencies passed all six tests. No new dependency installation was required.

The assignment commit contains isolated corrections and truthful BLOCKED evidence. Ordinary push goes to the existing origin/main. No force push, branch rewrite, Roblox publication or protected file change is part of delivery. Final commit identity and advertised remote equality are recorded in the completion response after push verification.

## Appendix — every final case result

Both recorded runs have the status shown below. JSON files contain full diagnostics and exact failure output.

### Recovery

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

### Original persistence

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

### Isolated adapter readiness

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| J01 isolated 006.4 Mock supports 006.4 service debit and Flush | PASS | PASS |
| J02 006.4 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL |
| J07 isolated 006.4 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |

### Remediated persistence

| Case | Run 1 | Run 2 |
| --- | --- | --- |
| Reliability0064 P01 new profile | PASS | PASS |
| Reliability0064 P02 existing profile | PASS | PASS |
| Reliability0064 P03 successful save and reload | PASS | PASS |
| Reliability0064 P04 failed save retains income | PASS | PASS |
| Reliability0064 P05 retry after failed save and reload | PASS | PASS |
| Reliability0064 P06 player departure saves before reload | PASS | PASS |
| Reliability0064 P07 departure failure then successful retry | PASS | PASS |
| Reliability0064 P08 shutdown saves loaded profiles | PASS | PASS |
| Reliability0064 P09 shutdown rejects later Load | PASS | PASS |
| Reliability0064 P10 shutdown fences pending Load | FAIL | FAIL |
| Reliability0064 P11 departure during held transaction | PASS | PASS |
| Reliability0064 P12 interrupted committed transaction reloads | PASS | PASS |
| Reliability0064 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Reliability0064 P14 duplicate receipt after reload | PASS | PASS |
| Reliability0064 P15 receipt after later revision and reload | PASS | PASS |
| Reliability0064 P16 receipt fingerprint mismatch | PASS | PASS |
| Reliability0064 P17 conflicting revision fences stale write | PASS | PASS |
| Reliability0064 P18 concurrent players remain independent | PASS | PASS |
| Reliability0064 P19 active session ownership conflict | PASS | PASS |
| Reliability0064 P20 stale writer after explicit handoff | PASS | PASS |
| Reliability0064 P21 failed Flush with concurrent income | PASS | PASS |
| Reliability0064 P22 repeated Flush and income are conserved | PASS | PASS |
| Reliability0064 P23 successful 100 coin debit | PASS | PASS |
| Reliability0064 P24 acknowledged income survives interruption | FAIL | FAIL |
| Reliability0064 P25 boundary fresh mock has no durability | PASS | PASS |

### New targeted regressions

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
