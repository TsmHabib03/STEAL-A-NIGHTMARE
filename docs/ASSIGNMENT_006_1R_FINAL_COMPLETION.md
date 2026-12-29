# Assignment 006.1R — Final Completion Report

**Verdict: BLOCKED.** The accounting repair was not integrated into production. The required commit/Flush regression matrix is incomplete, and the isolated proposal has not been verified.

## Defect and proposed repair

The existing commit path derives accrued income from a live balance delta after an adapter write. That can confuse a transaction debit with income. The isolated proposal snapshots the balance and IncomeSinceCheckpoint before the write, then credits only a positive live-balance change after success. Its Flush path subtracts snapshot-included income after a definite failed write and leaves income earned during the write pending.

That approach is still a proposal. Its concurrency behavior, including ambiguous writes and flush rollback, has not passed the requested regression tests.

## Harness recovery and test results

The disposable place was opened at the temporary Economy-0061-Isolated.rbxl path. The intended module paths were explicitly selected as ServerScriptService.NightmareServer.ProfileService and ServerScriptService.NightmareServer.MockPersistence. The harness accesses the MockPersistence test controls through that exact module. The server-side hatch RemoteFunction was removed from the profile-level test path.

The isolated MockPersistence copy had a declaration-order defect because its test methods called copy before the local function was declared. That copy was corrected for test use only. It was not copied into production.

| Required case | Result |
| --- | --- |
| Initial profile at 100 coins | Inconclusive |
| Successful 100-coin debit | A direct isolated probe passed once, live/stored 0 and revision 1 |
| Live/stored reconciliation | Partial probe only |
| Income during yielding commit | Inconclusive, controlled harness timed out |
| Insufficient balance, duplicate hatch, replay | Not verified |
| Definite failed commit and subsequent write | Not verified |
| Successful and failed Flush | Not verified |
| Income during successful/failed Flush | Not verified |
| Repeated Flush and ambiguous write | Not verified |
| Ownership, receipt and pedestal placement matrix | Not verified |

The controlled-yield runner stalled in Studio. A subsequent flush probe also stopped responding. These outcomes are inconclusive, not passes.

## Source and integration

The isolated proposal remains at Assignment006-Isolated/src/server/ProfileService.lua. The test-only MockPersistence change remains under Assignment006-Isolated/src/server/MockPersistence.lua. No temporary runner was added to the production Rojo source.

The main src/server/ProfileService.lua was not changed. No production integration or Rojo build was attempted because the regression gate did not pass. Production MockPersistence, DataStore configuration, and the unified FULLMAP were left untouched. DataStore remains disabled.

## Integrity checks

| File | SHA-256 |
| --- | --- |
| Forgotten-Dreamyard-005.1-Collision.rbxl | 7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E |
| Temporary Dreamyard-0052 audit snapshot | 7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E |
| Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl | 457BEF365381E7E7ABC4C62F61EBE4599637542F332FD647F76DDA3FDC5C03E2 |
| Forgotten-Dreamyard-006-Egg-Tucklet-Integration.rbxl | CC841E31A3CEE7AF36D85739001A110E5854FF7EF82114BF9BB7FCC7D89BC6FA |

All four hashes match the previously recorded values. No upload, publication, commit, or push was performed.

## Remaining limitation

The repair needs a deterministic disposable test harness that can run adapter writes without blocking the Studio command session. Until the full matrix passes independently, neither the isolated code nor a production integration can be considered verified.

**Final status: BLOCKED.** Required commit and Flush behavior remains unverified, integration is incomplete, and no production source has been changed.
