# Assignment 006.1R — ProfileService Refund Repair

**Status:** Blocked before integration. No production-source or place changes were made for this assignment.

## Root cause under investigation

The existing commit path calculates post-write accrued currency as the difference between the live balance after an adapter yield and the original proposed balance. When a transaction snapshot contains a debit, that comparison can classify the debit as income and refund it. Flush also needs separate accounting for income included in the attempted snapshot and income added while the write yields.

## Isolated patch prepared

An unverified patch was prepared in `Assignment006-Isolated/src/server/ProfileService.lua`. It snapshots the live balance and dirty-income counter at write start, adds only the positive live-balance delta after a successful or reconciled ambiguous write, and tracks income after the write snapshot separately. Flush rollback subtracts only the amount included in its failed snapshot.

An instrumented MockPersistence test adapter was also prepared in the isolated source copy to inject yields, definite failures, and ambiguous results. These changes have not been copied to the main `src/` tree.

## Regression test matrix

| Case | Result |
| --- | --- |
| 100-coin hatch debit, persisted/live balance | Not verified |
| Income during yielding commit | Not verified |
| Insufficient balance | Not verified |
| Duplicate hatch and replay | Not verified |
| Failed adapter write atomicity | Not verified |
| Subsequent transaction after failure | Not verified |
| Ambiguous write reconciliation | Not verified |
| Successful Flush with concurrent income | Not verified |
| Failed Flush with concurrent income | Not verified |
| Repeated Flush after failure | Not verified |
| Receipt and unique creature ownership | Not verified |

The disposable Studio test harness did not complete. The first run loaded the old in-Studio MockPersistence module, and a later harness attempt called a client-only RemoteFunction from the server. Consequently there are no passing regression results to support integration. The isolated test place has temporary test changes and should not be treated as a verified deliverable.

## Before and proposed after behavior

Before, transaction debits can be included in a balance-difference calculation and misread as income. Proposed behavior keeps transaction snapshot balance changes separate from positive income accrued while the adapter yields. For Flush, a failed write restores only snapshot-included income while preserving income earned during the yield. This behavior remains unverified.

## Files modified for this attempt

- `Assignment006-Isolated/src/server/ProfileService.lua`
- `Assignment006-Isolated/src/server/MockPersistence.lua`
- Disposable test place at `%TEMP%\Dreamyard-Economy-ee7d4ccd\Economy-0061-Isolated.rbxl`
- This report

Main `src/server/ProfileService.lua`, the unified FULLMAP, protected snapshots, and production DataStore configuration were not modified by this attempt. DataStore was not enabled. No upload, publish, commit, or push occurred.

## SHA-256 verification

| Protected or reference file | SHA-256 |
| --- | --- |
| `Forgotten-Dreamyard-005.1-Collision.rbxl` | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| `%TEMP%\Dreamyard-0052-Audit\Audit-Inspection-0052.rbxl` | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | `457BEF365381E7E7ABC4C62F61EBE4599637542F332FD647F76DDA3FDC5C03E2` |
| `Forgotten-Dreamyard-006-Egg-Tucklet-Integration.rbxl` | `CC841E31A3CEE7AF36D85739001A110E5854FF7EF82114BF9BB7FCC7D89BC6FA` |

## Remaining limitations and recommendation

No test case can be claimed as passing. The patch may contain correctness issues beyond the harness blockers, so it should not be integrated yet. Next, repair the disposable test harness to exercise ProfileService mutations directly with the instrumented adapter, assert persisted and live records at each yield boundary, and rerun the full matrix. Integrate only after every critical case passes with no unexplained balance difference.
