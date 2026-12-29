# Assignment 006.1R-I — Transaction recovery, queue integrity and ambiguous commits

**Verdict — PASS for isolated deterministic acceptance**

Tested on 2026-12-29 with Roblox Studio `0.751.0.7511605`. The final suite passed **50 of 50 cases**, then passed **50 of 50 again in fresh Play**, with **zero unexpected timeouts** in either run. The suite contains 21 scenarios mapped from H and 29 targeted regressions. No permanent queue lock, duplicated revision, duplicated income, lost income or inconsistent receipt was observed in those cases.

**This does not complete the production accounting repair. Nothing was integrated.** Production still exhibits the known debit-refund defect in the explicitly labeled negative control. Cloud durability and the gameplay acceptance matrix remain unverified.

## Scope and preserved artifacts

Read the project README, decision log, roadmap, Prototype 001 specification, technical architecture, persistence implementation plan and the complete [H investigation](ASSIGNMENT_006_1R_HARNESS_INVESTIGATION.md). Inspected the exact two failing cases and the isolated implementation before making a separate working copy. The existing module/adapter/per-profile queue architecture was retained.

The old H source and harness were preserved. Corrections exist only in a new disposable source copy and test harness.

| New or modified file | Purpose |
| --- | --- |
| [Recovery ProfileService](../Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua) | Isolated queue, outcome, revision, income and receipt corrections |
| [Recovery invariants](../Assignment006-Isolated/Recovery0061I/INVARIANTS.md) | Explicit service, adapter and lifecycle contracts |
| [BarrierAdapter](../tests/economy-recovery/BarrierAdapter.lua) | Operation-scoped entry/release barriers and faults before/after side effects |
| [Fixture](../tests/economy-recovery/Fixture.lua) | Fresh subjects, structural negative-ID players, tracked workers and cleanup |
| [Original scenario cases](../tests/economy-recovery/ProfileService_Test.lua) | 21 H scenarios mapped to I's recovery contract |
| [Targeted cases](../tests/economy-recovery/TransactionRecovery_Test.lua) | 29 additional recovery cases |
| [RunUnitTest](../tests/economy-recovery/RunUnitTest.lua) | Asynchronous execution, bounded waits and paginated diagnostics |
| [BuildHarness](../tests/economy-recovery/BuildHarness.ps1) | New minimal temporary Rojo place with a DataStore error sentinel |
| [Harness README](../tests/economy-recovery/README.md) | Reproducible build, run, collection and receipt contract |
| This report and [evidence](evidence/assignment0061i-case-results.txt) | Results and verification |
| [Decision log](DECISION_LOG.md) | Scoped authorization and result entry |

The production tree, both pre-existing Rojo configurations, FULLMAP and protected snapshots were not edited. No DataStore was activated. No publish, upload, commit or push was performed. The generated harness was exercised in a dedicated disposable Studio, separate from the concurrently running Assignment 006.2 QA place. The dedicated harness was returned to Edit.

## Root causes

### Readiness and permission to finish shared one event

The old MockPersistence's TestWaitForWrite waited on the same event as Update. The test could not acknowledge entry and then add income before releasing the writer. Release-before-gate creation was lost, and global one-shot failure controls could be consumed by a different attempt.

The violated synchronization invariant is that entry acknowledgement must be independent of release permission. The replacement uses distinct latched predicates for each planned operation.

### Reset erased the only reference to a live gate

TestReset cleared the controls table while Update still awaited its event. The delayed callback checked the erased table entry before firing. A later explicit release also had no reference. The original mutation retained queue ownership, so the following Flush waited before reaching its adapter.

The replacement rejects reset while any operation is active or a lease is held. A permitted reset advances an epoch, and old barrier handles are rejected. It does not clear live gates.

### Exceptions bypassed leaveQueue

H called the transform and adapter between enterQueue and leaveQueue without protected cleanup. A thrown exception escaped before release. Subsequent Flush or Mutate then waited indefinitely.

The isolated correction routes Mutate, Flush, Reconcile and Close through one protected ownership helper. Normal returns, validation failures and caught exceptions all reach its single ownership-release path. A waiter that expires returns Busy without clearing another coroutine's ownership.

### Previous success introduced asymmetric Writer metadata

After a successful H commit, live Data included Writer. The next proposed record inherited it. Unknown reconciliation removed Writer only from the retrieved record, so structurally equal gameplay data failed comparison. Both failing H cases had stored revision 2 and live revision 1.

The correction canonicalizes both sides and excludes Writer from live gameplay Data. Token and generation remain independently checked. Matching gameplay never bypasses ownership fencing.

### Unknown responses had insufficient retained recovery state

An unresolved Unknown needs the original expected revision, proposed atomic record and income snapshot boundary. Reissuing an independent mutation without that identity risks duplicate application or an incorrect rollback.

The correction retains a pending descriptor until a guarded read proves the write absent or confirms its exact next revision and content. Later commands reconcile this descriptor before writing.

### Additional income and lease boundaries

H deliberately subtracted pre-snapshot income after definite Flush failure. Assignment I explicitly requires no lost income, so the isolated correction retains every accepted earning for retry. Also, the income snapshot must precede a potentially yielding transform. Capturing it only when adapter Update begins loses earnings that arrived during staging.

An Acquire exception can occur after lease acquisition. Creating a new token on the next Load would conflict with the service's own earlier lease. The isolated correction retains the acquisition identity across failed Load calls.

The exact historical stalled command sequence remains unavailable. H established reproducible mechanisms, and this assignment repairs those mechanisms. No inherent Studio yield failure was reproduced.

## Invariants and exact corrections

| Required invariant | Enforcement |
| --- | --- |
| Every queued mutation eventually releases ownership | withQueue uses xpcall and one cleanup path for every returned or thrown operation |
| Exceptions cannot permanently lock the queue | Transform faults discard the clone, adapter faults are classified and queue cleanup still runs |
| A committed revision is never applied twice | applyCommitted requires the same pending descriptor and expected live revision, then clears Pending |
| Ambiguous response does not mean failed transaction | Update/Release exceptions are Unknown, and unresolved writes remain pending |
| Reconciliation includes previously committed revisions | Comparison expects exactly Expected + 1 and canonicalizes both records after every earlier write |
| Income is neither lost nor doubled | A confirmed write consumes only the income counter captured with its snapshot |
| Flush cannot roll back later income | Failed Flush retains all earnings, while confirmed snapshots leave later earnings dirty |
| Failed transactions cannot partially grant or debit | Currency, creature, entitlement and receipt changes stay in one staged record until confirmed |

These ownership guarantees assume an adapter call returns or throws within its contract and its storage attempt has finished when it returns. Blindly unlocking an indefinitely suspended writer would let it resume alongside a new owner. External forced task cancellation and non-yielding infinite loops are outside this acceptance boundary.

### Outcome and revision handling

1. Capture Expected, a canonical proposed record and IncomeAtSnapshot before writing.
2. Accept Committed only if ownership, schema, expected next revision and full proposed gameplay payload match.
3. For an exception, Unknown or other non-confirmed result, perform a guarded Acquire using the same token/generation.
4. A matching Expected + 1 record applies once. A confirmed Expected revision permits retry under the adapter's revision-immutability contract.
5. Unreadable state remains Unknown. A foreign writer or unexpected committed revision/content remains blocked for recovery.
6. Reconcile with no pending descriptor returns Idle and performs no Update.
7. Flush rechecks Dirty after acquiring ownership, so a queued clean repeat does not create another revision.

The Update retry limit remains four in the test configuration. Exhaustion is reported as Unavailable only after guarded reads confirm the expected revision remained unchanged. A timeout alone never proves a storage failure.

### Income accounting

Let I be the cumulative uncheckpointed income counter and S its value when the proposed snapshot is cloned. On confirmed commit, only I − S is added above the committed record and retained as dirty income. Repeated reconciliation cannot add that delta twice because the descriptor is cleared on its first application.

A failed Flush leaves I and the live balance intact. For the tested +10 snapshot and +3 concurrent earnings, failure leaves live/stored 113/100 at revision 0. The next confirmed Flush produces 113/113 at revision 1.

### Receipts

Mutate accepts an optional third argument containing a stable Id and Fingerprint. Its Fingerprint, committed Revision and Result are saved in the same atomic record as the debit and creature grant.

- Matching replay returns a cloned saved result without invoking the transform or Update.
- A receipt from an earlier committed revision remains valid after later writes.
- Different fingerprints for one ID return ReceiptConflict.
- Later transforms cannot edit or remove existing receipts.
- Failed staged mutations leave neither their gameplay change nor their receipt behind.
- Replay after mock Close/Load and concurrent replay both preserve one committed result.

Existing two-argument calls remain supported. They do not gain generic replay protection without caller-supplied stable operation identity. No production caller was changed.

The local proposal uses a provisional 64-entry receipt ceiling, 1–80-byte operation IDs and 1–256-byte fingerprints. No acknowledged receipt is evicted automatically. Capacity rejects new receipted operations with ReceiptLimit while allowing existing replays. These are implementation choices requiring review before integration, including a retention policy and supported serializable result schema.

### Acquisition and close recovery

Load has exception-safe loading cleanup and retains its token/generation across failed acquisition responses. Exceptions after lease acquisition therefore retry the same session identity. Close retains a closing profile if the final Flush or Release fails, rejects new income after closing begins and permits idempotent Close retry. A Release exception after its side effect is covered independently.

## Reproducible procedure and harness

The [README](../tests/economy-recovery/README.md) provides all commands. Build with the existing Rojo binary.

```powershell
& ./tests/economy-recovery/BuildHarness.ps1
```

Open the newly returned temporary Harness.rbxl in a disposable Studio. Verify zero PlaceId/GameId and the disabled manual runner, then start Play. Execute on the server.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start()
```

Retrieve a summary in a separate command.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

Retrieve diagnostic pages with poll(1, 5), poll(6, 5) and successive offsets through 46. A summary poll intentionally returns an empty cases array. Pagination was added after the full diagnostic payload exceeded the MCP response limit.

Each accounting case plans its outcomes, starts a tracked worker, awaits entry, injects income if relevant, releases the latched barrier and awaits completion. No arbitrary delay establishes the interleaving. The runner uses an 8-second case guard, 3-second cleanup and worker guards, and 2-second adapter barrier guards. Queue contention has a 1-second test budget.

The double supports faults before and after Acquire, Update and Release side effects. Fresh module clones and adapters isolate cases. Cleanup records unused plans, cancels tracked workers and shuts down normal fixtures. The production negative control is explicitly discarded and fresh Play clears its scheduler.

The generated place contains no map, CollectionService, gameplay client, player lifecycle wiring or test RemoteFunctions. DataStore construction raises immediately. Structural negative-ID players and in-memory records are used throughout.

Final build location was `%TEMP%/SAN-0061I-477f1232557e4675a4190fb78736920f`. Its [manifest](evidence/assignment0061i-final-manifest.json) matches all nine tested source/harness inputs. Rebuilds use a new directory.

## Original 21-case results and contract changes

The **unchanged H suite against the unchanged H proposal** was rerun and again produced **21 run, 19 passed, 2 failed, zero unexpected timeouts**. The two failures were ambiguous commit and ambiguous Flush after a prior successful revision. See the [historical rerun JSON](evidence/assignment0061i-historical21.json). This historical baseline is expected to remain failing and is excluded from I's passing acceptance count.

The Original21 group carries all 21 scenarios forward. It is a mapped regression suite, with five explicit assertion changes.

- Original cases 9 and 10 expected discarded snapshot earnings after failed Flush. I's no-lost-income requirement changes the expected balances from 100 and 103 to 110 and 113.
- Original cases 19, 20 and 21 deliberately passed when the legacy helper, reset or exception lock defect reproduced. I requires the corrected readiness, safe reset and queue recovery behavior.
- Case 4 remains the unchanged-production negative control. Its pass confirms the known defect, and is never counted as production repair evidence.

No original H file or historical result was rewritten. The following 21 mapped cases passed in both final runs.

| # | Scenario | Result in both runs | Recorded observations |
| --- | --- | --- | --- |
| 1 | Harness cancels a stalled yielding worker | PASS | expected timeout caught and worker cancelled |
| 2 | Harness release before entry is latched | PASS | live=0 stored=0 revision=1 |
| 3 | Harness missing release has a named deadline | PASS | adapter release timeout never-released |
| 4 | Control reproduces production debit refund | PASS | REPRO live=100 stored=0 revision=1 |
| 5 | Commit successful 100 coin debit | PASS | live=0 stored=0 revision=1 |
| 6 | Commit preserves income during yielding debit | PASS | live=100 stored=100 revision=0. live=107 stored=100 revision=0. live=7 stored=0 revision=1. live=7 stored=7 revision=2 |
| 7 | Flush succeeds and repeated clean Flush is a no op | PASS | live=110 stored=110 revision=1 |
| 8 | Flush success preserves income after snapshot | PASS | live=113 stored=110 revision=1. live=113 stored=113 revision=2 |
| 9 | Flush definite failure retains its snapshot income | PASS | live=110 stored=100 revision=0. live=110 stored=110 revision=1 |
| 10 | Flush failure preserves income during write and retry succeeds | PASS | live=113 stored=100 revision=0. live=113 stored=113 revision=1 |
| 11 | Commit failure permits subsequent successful debit | PASS | live=100 stored=100 revision=0. live=0 stored=0 revision=1 |
| 12 | Commit ambiguous result reconciles and subsequent write succeeds | PASS | live=4 stored=0 revision=1. live=4 stored=4 revision=2 |
| 13 | Commit ambiguous non write retries once | PASS | live=0 stored=0 revision=1 |
| 14 | Flush ambiguous result preserves concurrent income | PASS | live=113 stored=110 revision=1. live=113 stored=113 revision=2 |
| 15 | Flush unresolved Unknown preserves income for subsequent successful write | PASS | live=113 stored=100 revision=0. live=113 stored=113 revision=1 |
| 16 | Commit ambiguous result after prior success reconciles | PASS | returned=true error=nil live=1 stored=1. live=1 stored=1 revision=2 |
| 17 | Flush ambiguous result after prior success reconciles | PASS | returned=true error=nil live=113 stored=113. live=113 stored=113 revision=2 |
| 18 | Queue drains after a normally released adapter barrier | PASS | live=80 stored=80 revision=2 |
| 19 | Entry barrier acknowledges readiness independently of release | PASS | live=0 stored=0 revision=1 |
| 20 | Reset rejects an active write and preserves queued Flush | PASS | live=1 stored=1 revision=2 |
| 21 | Queue recovers after an adapter exception | PASS | live=100 stored=100 revision=0. live=101 stored=101 revision=1 |

## New regression results

All 29 targeted cases passed in both final runs. Cases without coin notes retain adapter history, snapshots and exception traces in the full JSON evidence.

| # | Scenario | Result in both runs | Recorded observations |
| --- | --- | --- | --- |
| 1 | Acquire exception retries safely | PASS | live=100 stored=100 revision=0 |
| 2 | Acquire exhausted exceptions permit a later Load | PASS | live=100 stored=100 revision=0 |
| 3 | Acquire exception after lease acquisition reuses the session | PASS | live=100 stored=100 revision=0 |
| 4 | Update exception before side effect permits successful retry | PASS | live=0 stored=0 revision=1 |
| 5 | Update exception after commit applies exactly once | PASS | live=0 stored=0 revision=1. live=0 stored=0 revision=1 |
| 6 | Reconciliation acquire exception retains outcome and income | PASS | live=7 stored=0 revision=1. live=7 stored=7 revision=2 |
| 7 | Release exception permits idempotent Close retry | PASS | Assertions and cleanup passed |
| 8 | Release exception after side effect is safely repeatable | PASS | Assertions and cleanup passed |
| 9 | Close retry after failed final Flush retains earnings | PASS | live=110 stored=100 revision=0 |
| 10 | Transform exception discards partial changes and releases queue | PASS | live=100 stored=100 revision=0. live=0 stored=0 revision=1 |
| 11 | Rejected mutation leaves no partial receipt or debit | PASS | live=100 stored=100 revision=0 |
| 12 | Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS | live=95 stored=90 revision=1. live=95 stored=90 revision=1. live=95 stored=95 revision=2 |
| 13 | Receipt replay after later revision does not debit or grant twice | PASS | live=20 stored=20 revision=2 |
| 14 | Receipt fingerprint mismatch rejects transaction reuse | PASS | live=0 stored=0 revision=1 |
| 15 | Committed receipt cannot be mutated by a later transaction | PASS | live=0 stored=0 revision=1. live=1 stored=1 revision=2 |
| 16 | Concurrent replayed transaction shares one committed receipt | PASS | live=0 stored=0 revision=1 |
| 17 | Concurrent Flush calls checkpoint one dirty snapshot once | PASS | live=110 stored=110 revision=1 |
| 18 | Failed Flush last retry preserves all income for next mutation | PASS | live=113 stored=100 revision=0. live=114 stored=114 revision=1 |
| 19 | Successive ambiguous revisions conserve concurrent income | PASS | live=76 stored=73 revision=3. live=76 stored=76 revision=4 |
| 20 | Failed transaction has no partial receipt and later retry succeeds | PASS | live=100 stored=100 revision=0. live=0 stored=0 revision=1 |
| 21 | Reset after Close fences stale barrier handles | PASS | live=0 stored=0 revision=1 |
| 22 | Repeated unresolved reconciliation eventually applies only one revision | PASS | live=6 stored=0 revision=1. live=6 stored=6 revision=2 |
| 23 | Busy queue waiter leaves owner intact and later work succeeds | PASS | live=80 stored=80 revision=2 |
| 24 | Reentrant mutation rejects safely without queue corruption | PASS | live=0 stored=0 revision=1 |
| 25 | Income during transaction staging remains pending after commit | PASS | live=97 stored=90 revision=1. live=97 stored=97 revision=2 |
| 26 | Receipt replay survives Close and Load in the mock session | PASS | live=0 stored=0 revision=1 |
| 27 | Reconciliation rejects matching gameplay with a foreign Writer | PASS | live=1 stored=1 revision=2 |
| 28 | Receipt capacity rejects a new operation while replay remains valid | PASS | live=90 stored=90 revision=1 |
| 29 | Exhausted Acquire exceptions after side effects retain lease identity | PASS | live=100 stored=100 revision=0 |

## Executed runs and output

| Run | Cases | Passed | Failed | Unexpected timeouts |
| --- | --- | --- | --- | --- |
| Unchanged H baseline | 21 | 19 | 2 | 0 |
| Earlier repaired development run | 45 | 45 | 0 | 0 |
| Final I suite | 50 | 50 | 0 | 0 |
| Final I fresh-Play repeat | 50 | 50 | 0 | 0 |

The timeout cancellation and missing-release cases intentionally catch their named timeout conditions. They establish diagnostic behavior and are excluded from unexpected-timeout counts. Injected faults also produce expected warning traces in Output.

```text
[PASS] Commit ambiguous result after prior success reconciles | returned=true error=nil live=1 stored=1 | live=1 stored=1 revision=2
[PASS] Flush ambiguous result after prior success reconciles | returned=true error=nil live=113 stored=113 | live=113 stored=113 revision=2
[SUMMARY] 50 run, 50 passed, 0 failed, 0 timeouts
```

Evidence is saved as [final structured results](evidence/assignment0061i-final-run.json), [fresh-Play structured results](evidence/assignment0061i-repeat-run.json), [final Studio Output](evidence/assignment0061i-final-output.json), [repeat Studio Output](evidence/assignment0061i-repeat-output.json) and a [compact case transcript](evidence/assignment0061i-case-results.txt). The [development results](evidence/assignment0061i-development-run.json) and [development manifest](evidence/assignment0061i-development-manifest.json) preserve the earlier 45-case stage.

Both case groups were executed within each full final run. Separate filtered/group-only runs were not performed.

## SHA-256 verification

The [baseline](evidence/assignment0061i-baseline.json) captured 85 existing files before corrections. The [integrity evidence](evidence/assignment0061i-integrity.json) records 84 unchanged files and one changed file in the separately active Assignment 006.2 QA workspace. All production sources, the original isolated source, the original H harness/report, Rojo configurations, FULLMAP and protected snapshots matched baseline.

The exception is `Assignment006_2/Dreamyard-006_2-QA.rbxl`, which was open in the separate QA Studio. Its hash changed from `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` to `4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666`. This assignment did not operate on or save that place. The external difference was preserved. No claim is made that all workspace files stayed unchanged.

| Artifact | SHA-256 |
| --- | --- |
| Production ProfileService, unchanged | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| H proposal, unchanged | `DE6D61FA3A9AE5FC25FB4C5B6B8C0488960BDEFE3EA477B79DBEBA967E333076` |
| I disposable ProfileService, tested | `C66E95CA122ABD123C9C676B587EDE1362C8465DA4792EE9BFE92FAE72DEBF26` |
| Unified FULLMAP, unchanged | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| Collision snapshot, unchanged | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| Egg/Tucklet integration snapshot, unchanged | `7D9D1F1FE7ABECC092BADE90F571C53FA16CC3CE33DEB5F0C99BDF19895E9E25` |

The [final manifest](evidence/assignment0061i-final-manifest.json) records every tested harness input. The [artifact hash list](evidence/assignment0061i-artifact-hashes.json) covers new recovery source, documentation and evidence, excluding itself.

Documentation links, evidence counts, new-file whitespace and git diff --check were checked. Rojo builds and Studio runtime compilation/execution succeeded. A standalone static Luau type-analysis pass was not run because no analyzer was available in the command path.

## Remaining limitations and recommended next repair step

1. **Production remains unchanged and defective.** The accounting repair is not complete or integrated. Its negative-control refund remains reproducible.
2. **The double establishes its own explicit adapter contract.** A returned attempt must have finished its storage side effect, and a guarded read must be authoritative. Real cloud behavior, delayed callbacks, budget handling and crash durability were not exercised.
3. **The existing DataStoreAdapter has a separate schema inconsistency.** Inspection shows Acquire uses nested Writer, while Update/Release move ownership into root LeaseToken, Generation and LeaseExpiresAt. The I double consistently uses nested Writer. This pre-existing compatibility issue was neither repaired nor executed. It requires isolated adapter-contract work before any real adapter use.
4. **Caller identity and retention need integration review.** Stable operation IDs, fingerprints, receipt serialization and retention must be connected to trusted server callers. The provisional cap is not a production retention policy.
5. **Cancellation and process failure remain outside this proof.** Forced coroutine cancellation, an adapter that never yields/returns, server process loss and cross-server recovery cannot be certified by these local cases. A safe design must not clear ownership while an abandoned writer can still resume.
6. **Gameplay acceptance remains open.** Real RemoteFunction/Event requests, reconnect, departure/shutdown races across real players, insufficient-funds gameplay, ownership checks, 1/2/6-client contention, touch and performance matrices were not run here. Mock Close/Load is not a real reconnect.
7. Real clocks, GUID generation and retry jitter remain in the subject. Explicit barriers determine accounting order, so results are deterministic while elapsed times and identifiers can differ.

The next recommended repair is a separately scoped isolated adapter-contract and caller-identity review, followed by the outstanding lifecycle and gameplay matrix. Keep DataStore disabled. Main-source integration requires explicit owner authorization and is not an action authorized by this passing isolated verdict.

**Final verdict — PASS for Assignment 006.1R-I's isolated deterministic regression gate. Production accounting completion and integration remain unverified and unauthorized.**
