# Assignment 006.1R-H — Deterministic economy harness investigation

**Verdict — BLOCKED**

Investigated on 2026-12-29 using Roblox Studio `0.751.0.7511605` and local, unpublished test places. The replacement harness executes the requested debit and Flush cases without the previous execution stalls. The final saved run completed **21 cases, 19 passed, 2 failed, 0 unexpected timeouts**. Two reproducible ambiguous-result defects prevent a passing regression gate. **The accounting repair is not complete or approved for integration.**

## Scope and preserved work

Reviewed the README, decision log, roadmap, Prototype 001 specification, technical architecture, persistence implementation plan and all three preceding Assignment 006.1 reports. Inspected existing local changes before editing. They were preserved.

Main production source and the isolated ProfileService proposal were left unchanged. Test infrastructure was added only under [tests/economy-harness](../tests/economy-harness/README.md). The generated Rojo project and test places are under the system temporary directory. Neither existing Rojo project was synced or changed.

No DataStore was selected or activated. The generated test project contains an inert DataStore constructor sentinel that raises an error if selected. No FULLMAP edits, protected snapshot changes, uploads, publishing, commits or pushes were performed. One generated temporary harness file was saved locally when Studio's save prompt prevented closing it. That file was an investigation artifact, and was unrelated to the map and milestone snapshots.

## Findings about the previous stalls

### The controlled-yield helper waits for the wrong condition

The existing isolated MockPersistence implements `TestWaitForWrite` by calling `event.Event:Wait()` on the same event that `Update` uses to await permission to finish. It observes release, with no separate entry acknowledgement.

A caller that starts a write, calls `TestWaitForWrite`, then intends to add income and call `TestReleaseWrite` cannot reach its release instruction until the shared event fires. The automatic timer can mask this ordering error by eventually releasing both waiters. Any shorter test or command deadline expires first. The replacement test reproduced the helper remaining suspended until release.

There are additional synchronization hazards.

- If the gate has not been created, `TestWaitForWrite` immediately returns false. It does not wait for the write to enter.
- A release issued before gate creation is lost.
- `delaySeconds`, `failNext` and `ambiguousNext` are shared across users and attempts. Another write can consume them.
- One `TestFailNextWrite` produces one failed attempt. ProfileService retries up to four times, so it does not establish an exhausted-retry failure.
- The helper and Update both clear the same controls entry. The controls table combines lifecycle state with event ownership.

These controls cannot reliably establish the intended accounting boundary.

### Reset can strand Update and block a later Flush

`TestReset` clears `controls` while an Update may still be waiting on its BindableEvent. The delayed fallback fires only if `controls[userId]` still equals that event. Reset makes the condition false. A later `TestReleaseWrite` also has no reference to the event.

The reproduction starts a held debit, resets the adapter, adds income and starts Flush. Both the original Update and the queued Flush remain suspended after the old fallback deadline. The harness cancels the tracked workers and discards the entire fixture.

Flush is waiting in `enterQueue`, before its own adapter call. It has no independent deadlock in this reproduction. The original mutation still owns the queue.

### An escaped exception can permanently retain the profile queue

`Mutate` and Flush call their dependencies before `leaveQueue`, with no protected cleanup. A thrown transform or adapter error bypasses queue release. The test injects an adapter exception, catches the outward error and attempts a dirty Flush. Flush remains suspended before adapter entry. This is a separate robustness defect in the unchanged subject, beyond the old adapter's event synchronization.

Normal queueing was also tested. Two mutations contending behind a held adapter barrier completed at revisions 1 and 2 after release, with live and stored balances both 80. Queue contention alone does not reproduce the stall.

### Studio command execution and historical certainty

The old disposable file was inspected at `%TEMP%\Dreamyard-Economy-ee7d4ccd\Economy-0061-Isolated.rbxl`. Its saved state contained the isolated ProfileService and instrumented MockPersistence, with no persistent test runner, Jest-Lua or TestEZ installation. The exact historical command sequence and suspended thread state were unavailable.

Consequently, the defects above are confirmed, reproducible mechanisms for the reported symptoms. It cannot be established which reset, exception or command ordering occurred in the particular historical Flush probe. The earlier reports also record stale ModuleScript caching and a server call to a client-only RemoteFunction. Those earlier mistakes are documented history, and were not reenacted here.

Current execution evidence does not reproduce an inherent Studio yield failure. An independent server command containing `task.wait(0.02)` returned after approximately 0.0284 seconds. The suite's start command returned immediately, and separate poll commands retrieved complete results. All accounting operations ran through ProfileService APIs, without invoking a client RemoteFunction.

During a further repetition, the harness Studio instance disconnected and a different instance appeared on `Place1`. That instance was left untouched. The incomplete repetition is excluded from results. This connection interruption and a separate 60-second close/save-prompt wait are tooling/lifecycle events, and are not counted as accounting test timeouts.

## Harness architecture

The new [builder](../tests/economy-harness/BuildHarness.ps1) creates a new, minimal unpublished place. No map, art reconstruction, CollectionService, gameplay client, player lifecycle wiring or real storage adapter is loaded.

| Component | Responsibility |
| --- | --- |
| [BarrierAdapter](../tests/economy-harness/BarrierAdapter.lua) | Per-instance cloned records, lease/revision guards, explicit planned outcomes and separate latched entry/release barriers |
| [Fixture](../tests/economy-harness/Fixture.lua) | Fresh cloned ModuleScripts and adapter per case, structural negative-ID player stub, worker tracking, live/stored assertions and cleanup |
| [ProfileService_Test](../tests/economy-harness/ProfileService_Test.lua) | Independent accounting cases, negative control, synchronization tests and queue-stall reproductions |
| [RunUnitTest](../tests/economy-harness/RunUnitTest.lua) | Roblox fallback `t.test` convention, asynchronous start/poll boundary, bounded yielding workers, diagnostics and structured results |
| Generated templates | Unmodified isolated ProfileService, unmodified production read-only control and original isolated MockPersistence reproduction |
| Generated StorageConfig | Mock selection, four retries, 0.01-second retry base, effectively disabled automatic checkpoints and a short scheduler wake interval |
| DataStore sentinel | Raises immediately if a test accidentally selects the real-adapter constructor |

All templates, doubles and cases are under `ServerStorage.UnitTest`. The disabled `ServerScriptService.UnitTestRunner` is a manual affordance. The only shared module is the existing GameConfig. No test remotes are created. Engine/plugin internal remotes may exist in a normal Studio Play session, and are not used by these tests.

### Explicit synchronization procedure

1. Create a fresh fixture and plan a uniquely named adapter outcome.
2. Start the debit or Flush in a tracked worker.
3. Wait for the entry predicate. Inspect the cloned proposed record and unchanged stored record.
4. Call `AddIncome` while the write is confirmed held.
5. Set the release predicate. It remains set even if released before the writer starts waiting.
6. Await worker completion and compare live/stored balances and revisions.
7. Perform a subsequent checkpoint or mutation where relevant, then discard the fixture.

There is no automatic success timer in BarrierAdapter. A missing release raises a named deadline error. Each Update must consume an explicitly planned outcome. Four definite-failure plans exhaust all four attempts. Outcomes also cover committed-but-unknown, unknown-without-write, unresolved unknown and intentional exceptions.

### Bounds and diagnostic output

Barrier entry and release each have a 2-second guard. Worker completion has a 3-second guard. The whole case has an 8-second guard, and each cleanup has a 3-second guard. Start/poll MCP commands used 10-second tool limits and do not synchronously wait for the whole suite. The suite has a fixed case count, with no indefinite result wait inside a command.

Diagnostics retain each planned label, entered/released/completed flags, proposed snapshot, expected revision, adapter call history, live/stored records and exception traces. The runner cancels yielding case workers on timeout and attempts cleanup. Timeout self-tests verify cancellation and the named barrier error, then allow later cases to run. A non-yielding infinite loop cannot be preempted by these Luau deadline guards.

Interleavings are deterministic. Real scheduler timing, retry jitter, monotonic clocks and opaque GUID generation remain in the unchanged subject. Elapsed durations and GUIDs can vary without affecting expected accounting results. The legacy reset diagnostic intentionally observes the old timer after its configured deadline. No accounting case uses a sleep duration to decide when income should be added.

## Reproducible test procedure

The [harness README](../tests/economy-harness/README.md) contains the complete procedure and supported filters.

From the repository root, build a fresh place.

```powershell
& ./tests/economy-harness/BuildHarness.ps1
```

Open the returned `Harness.rbxl` in a disposable Studio instance. Verify the zero PlaceId/GameId and disabled manual runner, then start Play. Execute the following command on the server.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start()
```

Poll in a separate server command and retain its JSON plus Studio Output.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

Stop Play after each run. Fresh Play disposes checkpoint tasks in deliberately poisoned reproduction fixtures. Resetting a shared adapter while writes are pending is never used for recovery. The runner supports literal `Commit` and `Flush` filters for separate groups, although filtered runs were not separately executed during this investigation.

The final generated project was `%TEMP%\SAN-0061H-d8faa6fdba124ad79adfc3af507c77f3\harness.project.json`. Its [manifest](evidence/assignment0061h-manifest.json) records subject paths and hashes. Rebuilding creates a different temporary directory and records a new manifest.

## Executed tests and output

The initial full run executed 20 cases with 18 passes, 2 failures and no unexpected timeouts. The final run added an unresolved-Unknown case and richer stored-record diagnostics. It executed 21 cases with 19 passes, the same 2 failures and no unexpected timeouts. Expected fault reproductions are labeled `REPRO` in Output. A passing reproduction means the defect was observed, and does not establish safe production behavior.

Both local Rojo harness builds succeeded. Final checks passed for documentation links, new-file whitespace, evidence counts, all 23 integrity hashes and `git diff --check`. Git emitted existing LF/CRLF conversion warnings. A separate static Luau type-analysis pass was not run.

| Required case | Observed final-run result |
| --- | --- |
| Successful 100-coin debit | PASS. Live/stored 0, revision 1. Entitlement consumed, bound NM001 and receipt present |
| Income during yielding commit | PASS. At entry live/stored 100/100, proposed 0. After +7 and release, live/stored 7/0 at revision 1. Subsequent Flush produced 7/7 at revision 2 |
| Successful Flush | PASS. +10 produced live/stored 110/110 at revision 1 |
| Income during successful Flush | PASS. Snapshot 110 and concurrent +3 produced 113/110 at revision 1, then 113/113 at revision 2 |
| Failed Flush | PASS against the proposal's specified rollback behavior. Four Unavailable outcomes produced 100/100 at revision 0 |
| Income earned during failed Flush | PASS. +10 in snapshot and +3 while held produced 103/100 after failure. A subsequent successful Flush produced 103/103 at revision 1 |
| Repeated Flush | PASS. Clean repeats caused no Update. Repeats after successful or failed writes persisted the remaining income once |
| Ambiguous adapter result on first write | PASS. Committed-but-unknown debit reconciled once. Concurrent +4 survived, and the next write produced 4/4 at revision 2 |
| Ambiguous adapter result without a write | PASS. Confirmed old revision retried once and committed the debit at revision 1 |
| Ambiguous first Flush | PASS. Concurrent +3 survived reconciliation and was checkpointed later |
| Unresolved Unknown Flush | PASS. Preserved live/stored 113/100 at revision 0. A subsequent confirmed write produced 113/113 at revision 1 |
| Subsequent successful write after definite failure | PASS. Failed debit left 100/100, followed by successful debit to 0/0 at revision 1 |
| Ambiguous commit after a prior successful write | FAIL. Returned false/Unknown. Live 0 at revision 1, stored 1 at revision 2 |
| Ambiguous Flush after a prior successful Flush | FAIL. Returned false/Unknown. Both balances 113, live revision 1 and stored revision 2 |

Other executed checks passed their diagnostic contracts. They verified release-before-entry latching, bounded timeout cancellation, missing-release diagnostics, the unchanged production refund control, normal queue draining, the legacy helper waiting for release, legacy reset orphaning a write and queue retention after an adapter exception.

The saved final Output ends with the following lines.

```text
[FAIL] Commit ambiguous result after prior success reconciles | returned=false error=Unknown live=0 stored=1
[FAIL] Flush ambiguous result after prior success reconciles | returned=false error=Unknown live=113 stored=113
[PASS] Queue drains after a normally released adapter barrier | live=80 stored=80 revision=2
[PASS] Legacy helper waits for release instead of entry | live=0 stored=0 revision=1 | REPRO entry waiter stayed blocked until release
[PASS] Legacy reset strands Update and queues a following Flush | REPRO orphaned Update and queued Flush remained suspended past fallback
[PASS] Queue remains locked after an adapter exception | REPRO Flush blocked before adapter entry after escaped exception
[SUMMARY] 21 run, 19 passed, 2 failed, 0 timeouts
```

Full evidence is retained in the [initial JSON](evidence/assignment0061h-run1.json), [initial Output](evidence/assignment0061h-run1-output.txt), [final JSON](evidence/assignment0061h-run2.json) and [final Output](evidence/assignment0061h-run2-output.txt). Filtered runs and the interrupted further repetition are not included in these counts.

## Newly isolated ambiguous-result defect

The first successful commit replaces live `Data` with the adapter result, including `Writer`. A later proposed record therefore includes Writer too. In the Unknown branch, the comparison removes Writer from `actual`, but retains it in `wanted`. `sameValue` rejects the records even when all gameplay fields and the committed revision agree.

The [comparison evidence](evidence/assignment0061h-ambiguity-comparison.json) uses the actual final-run stored snapshots and proposed records. For both failing cases, comparison is false after removing Writer only from the stored record. Removing Writer from both makes the records equal. In both cases the stored revision is 2 and the live revision is 1.

This explains why a fresh-profile ambiguous test can pass while the same outcome after a prior successful write fails. No source repair was made. Keeping these two contract assertions failing prevents the harness from hiding the defect.

## Integrity verification

SHA-256 verification found all **23 baseline files unchanged**. This covers every file under main `src`, all 11 root `.rbxl` files, the isolated ProfileService proposal and its existing MockPersistence. The [integrity evidence](evidence/assignment0061h-integrity.json) includes complete before/after hashes.

| File | Preserved SHA-256 |
| --- | --- |
| Main `src/server/ProfileService.lua` | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| Isolated `ProfileService.lua` | `DE6D61FA3A9AE5FC25FB4C5B6B8C0488960BDEFE3EA477B79DBEBA967E333076` |
| Unified FULLMAP | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| Collision snapshot | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| Egg/Tucklet integration snapshot | `7D9D1F1FE7ABECC092BADE90F571C53FA16CC3CE33DEB5F0C99BDF19895E9E25` |

The current FULLMAP and egg-integration hashes already differed from the older reports before this assignment began. Their cause was not investigated. Preservation is verified against this session's captured baseline, and no historical hash match is claimed for those two files.

## Remaining blockers and recommended next repair

1. Repair ambiguous-result canonical comparison in a separately scoped isolated revision. Exclude storage-only Writer metadata consistently from both proposed and retrieved gameplay records, while retaining the adapter's token/generation fencing. Cover prior successful writes, repeated ambiguous outcomes and subsequent successful writes with these failing tests.
2. Add exception-safe queue release and explicit error handling in that isolated revision. A transform or adapter exception currently leaves later work waiting indefinitely. Cancellation and abandoned-writer behavior also need a defined recovery policy. Do not release a queue while its writer may still resume and commit.
3. Keep the explicit-barrier harness as the test boundary. Avoid restoring shared reset/failure hooks to production modules. Consider constructor-based dependency injection in a separately approved source refactor.
4. Re-run the full accounting matrix and the earlier gameplay acceptance matrix before proposing integration. Insufficient funds, duplicate/replayed hatch requests, real ownership checks, departure/shutdown, client reconnect, 1/2/6-client contention, touch behavior, performance and durable persistence were not validated here. Structural test IDs and the in-memory adapter do not establish those properties.
5. The exact historical stalled command sequence remains unavailable. The identified failure mechanisms are reproducible, with bounded diagnostics, but cannot reconstruct the lost historical thread state.

The immediate next step is an isolated repair of the Writer comparison and exception-safe queue handling, followed by this harness and the outstanding regression checks. Main-source integration, DataStore activation and publishing remain outside this assignment. **Final verdict — BLOCKED. The test execution path is usable, while the accounting repair remains incomplete.**
