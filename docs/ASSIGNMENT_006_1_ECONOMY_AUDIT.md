# Assignment 006.1 — Economy and Transaction Integrity Audit

**Audit date:** 2026-12-28  
**Target:** `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl`  
**Scope:** Local inspection and isolated Studio tests only. The unified place, protected snapshots, persistence configuration and production source tree were left unchanged. No publish, upload, commit or push occurred.

## Executive summary

The current game economy is server-owned and profile mutations are serialized per player. The starter hatch validates balance and ownership state, then intends to save the 100-coin debit, one-time hatch flag, bound NM001 grant and receipt in one revisioned profile mutation.

The balance audit found a confirmed refund defect in `ProfileService.commit`. On a successful commit it computes accrued income as `max(0, state.Data.Coins - proposed.Coins)`. During a hatch, the old live balance is 100 and the proposed balance is 0, so the difference is credited back after the debit commits. The persisted result is 0 while the in-memory result becomes 100. This is the source of the Assignment 006.1 refund behavior.

I reproduced the corrected arithmetic in an isolated Studio copy. With the same 100-to-0 hatch, both live and stored balances remained 0. I did not retain that correction or test hook in project source because this request was an audit and did not explicitly authorize implementation. A source-level fix and a full regression pass should be a narrowly scoped follow-up.

## Existing architecture

- `CollectionService.lua` owns server-side request validation, hatch, placement and plot assignment.
- `ProfileService.lua` validates profile records, serializes each player's writes, increments revisions and delegates updates to the selected adapter.
- `StorageConfig.lua` selects `Mock`. `MockPersistence.lua` holds cloned records in module memory for Studio/prototype use.
- `DataStoreAdapter.lua` contains an UpdateAsync-based adapter with writer tokens, generations, leases and revision checks. It is not selected or verified against an isolated Roblox experience.
- The client asks the server for state and sends action intent. It does not authoritatively set currency, ownership or placements.
- `GameConfig.lua` defines 100 starting Dream Coins, a 100-coin Starter Egg cost, +1 coin/sec per placed NM001 and a 0.35-second request cooldown.
- Hatch receipts are kept in the profile and also in a server-session table. Profile receipts make duplicate operation IDs recognizable after a committed hatch. The client’s current hatch request path does not supply a stable operation ID, limiting retry idempotency for a lost response.

## Verified functionality

| Case | Finding |
|---|---|
| Fresh profile | Studio mock profile starts with 100 coins and the starter entitlement available. |
| Successful hatch | Server grants one bound NM001 and consumes the starter entitlement. The original commit arithmetic refunds the 100-coin debit in memory. An isolated run with the corrected arithmetic showed both live and stored balances at 0 after hatch. |
| Insufficient balance | With live balance set to 0, the server returned `You need 100 Dream Coins to hatch the Starter Egg.` The profile stayed at 0 and the entitlement stayed available. |
| Duplicate hatch | A repeated hatch after the starter was used was rejected. A second operation ID does not bypass the one-time entitlement guard. |
| Failed save | With save failures injected, hatch returned `Save outcome could not be confirmed. Check your collection before retrying. Unavailable`. The 100-coin balance, starter entitlement, creature list and revision remained unchanged. This confirms the failed mutation was not partially applied. The retry budget was exhausted for this test profile, so the subsequent success attempt was inconclusive. |
| Ownership checks | Source validates that a placement creature ID exists in that player’s profile, validates slot range 1–3, enforces the bound starter’s pedestal 1 restriction, and rejects occupied or duplicate placement. A cross-player runtime case was not completed. |
| Placement and income | Prior unified-environment Play evidence showed the approved Tucklet on pedestal 1 and +1 coin/sec after placement. This audit’s isolated harness did not complete a fresh post-failure placement/income run. |
| Simultaneous requests | Not conclusively validated. The request cooldown rejects rapid calls, and the failed harness did not establish a clean concurrent transaction result. A two-client test remains required. |

## Persistence review

Milestone 003.2 work exists, but it is still prototype persistence.

Implemented in source:

- Profile schema validation and revisioned records.
- Per-player mutation queueing in ProfileService.
- Mock adapter with acquire, update and release operations.
- A DataStore adapter implementation using UpdateAsync, writer fencing and revision checks.
- Retry and ambiguous-commit reconciliation logic in ProfileService.
- Storage selection that deliberately remains on the Mock adapter.

Incomplete or unverified:

- Mock records do not survive a server process restart or reconnect to a new server.
- The DataStore adapter is not selected and has no isolated cloud test evidence. Durable restart, lease expiry, conflict, throttling, shutdown and ambiguous-write cases remain unverified.
- Income is committed through the profile mutation path at one-second intervals. Persistence cadence and acceptable crash-loss behavior have not been validated for a durable adapter.
- Hatch requests do not currently carry a stable client operation ID, which weakens safe retry behavior after a lost response.
- `tests/persistence_smoke.server.lua` is stale. It calls removed `ProfileService.Test*` methods and should not be treated as passing evidence.
- The 003.2 implementation plan itself records that no DataStore access is approved or tested and that a test-only harness must replace the stale smoke test.

## Security concerns

- Currency, hatch entitlement, creature ownership and placement are changed on the server. The client sends intent, which is the correct authority boundary.
- Request throttling, cost, one-time hatch, collection capacity, placement ownership and pedestal constraints are checked server-side.
- The commit refund defect is an integrity issue. It can return the hatch cost to the live balance after a valid transaction.
- Stable operation IDs are only useful when callers provide them. The current client request path does not, so a transport retry is not clearly idempotent.
- Cross-player placement rejection and simultaneous two-client transactions still need direct multiplayer evidence.
- Mock persistence must not be described as durable player persistence. Do not enable the DataStore adapter without an approved isolated target and acceptance matrix.

## Changes implemented

No gameplay or persistence changes were retained. Temporary edits and test hooks used in the isolated test place were removed from the isolated source copy after the audit. The unified FULLMAP and protected snapshots were not edited.

## Test evidence and limitations

Studio MCP tests were run against a disposable local copy in the system temporary directory, not against the unified place. Evidence observed directly included:

- The unmodified commit path’s live-vs-proposed coin arithmetic and the post-hatch refund symptom.
- A corrected-arithmetic isolated run where a 100-coin hatch left live and stored balance at 0.
- Insufficient-funds rejection at 0 coins.
- Duplicate hatch rejection.
- Failure-injected hatch rejection with unchanged profile balance, entitlement, creature list and revision.
- Existing unified-place Play evidence remains the source for pedestal fit and passive income. It was not rerun as part of this economy-only audit.

The failure-injection test exhausted the adapter’s retry budget, so a later success in that same session was not evidence. The cross-player and simultaneous-transaction cases were not completed. No claims are made that those cases passed.

## Remaining blockers

1. Assignment 006.1 still needs an approved isolated implementation to fix the refund calculation.
2. A clean test harness is needed for both adapter retry behavior and gameplay transactions. The current persistence smoke test cannot run as written.
3. Durable persistence acceptance requires an explicitly approved isolated Roblox experience, test namespace and multiplayer/restart fault matrix.
4. Two-client ownership and simultaneous hatch tests remain open.

## Recommended next assignment

Authorize a narrow local-only Assignment 006.1 repair in an isolated working copy. Correct the ProfileService commit accounting so only income accrued while an adapter write is yielding is added after commit. Add a supported test harness outside the production Rojo tree, then verify successful debit, insufficient funds, duplicate/replayed hatch, failed/ambiguous write, placement ownership, concurrent requests, income and balance reconciliation. Keep DataStore enablement, publication and cloud tests under separate approval.

