# Assignment 006.1R-I isolated recovery invariants

This is a disposable local correction derived from the unchanged H proposal. It is excluded from the main Rojo tree. Production integration and DataStore activation are not authorized.

## Transaction and synchronization contract

1. Each admitted queue owner releases ownership on normal completion, validation rejection or a caught exception. Queue waiters receive a bounded Busy result if contention exceeds their budget. Adapter calls must return or throw within their execution contract. External task cancellation and an indefinitely suspended third-party adapter cannot be made safe by blindly releasing ownership.
2. Transform, acquire, update and release exceptions are contained. Transform exceptions discard the staged copy. Update exceptions have an unknown outcome until reconciled. Release exceptions retain the closing profile for an idempotent close retry.
3. A pending write stores its expected revision, proposed gameplay record and income counter at snapshot time. A matching committed record at expected revision plus one is applied once. Repeated reconciliation with no pending record is a no-op.
4. Unknown response is a pending outcome. It does not authorize rollback or another independent mutation. Future commands first reconcile the pending record. A confirmed unchanged revision permits a retry. An exact next revision confirms success. Unexpected content or revisions remain blocked for recovery.
5. Both proposal and returned record exclude Writer during gameplay comparison. Writer token and generation are checked separately before accepting a returned record. A prior successful write does not contaminate later comparison or replay.
6. The live uncheckpointed-income counter includes every accepted AddIncome call. Confirmed writes consume only the snapshot counter. Income after the snapshot remains live and dirty. A definite failed write retains all earned income for retry. This supersedes H's snapshot-income rollback expectations under the owner's explicit no-lost-income requirement.
7. Flush never subtracts earned income. Failed and unknown snapshots retain their pending earnings. A successful retry persists them once. Concurrent dirty Flush calls recheck the dirty state after acquiring ownership.
8. Currency, creatures, entitlement and receipt changes are staged in one cloned proposed record. A failed or rejected mutation changes none of those staged fields in the live profile. Confirmed reconciliation applies the complete proposed outcome atomically.

## Receipt contract

An optional third Mutate argument supplies a stable operation Id and Fingerprint. Its result and committed Revision are stored in the same profile update as the gameplay changes. A matching receipt returns its prior result without running the transform or writing again, including after later committed revisions. Reusing an Id with a different Fingerprint is rejected. Existing two-argument callers remain supported and must supply their own operation identity before claiming replay safety.

## Test-double lifecycle

Each planned operation owns a latched entry predicate and a separate latched release predicate. Readiness does not await release. Reset is rejected while any operation is active or any session lease is held. No reset clears a live gate. Successful reset advances a test generation, and old barrier handles are rejected. Test controls exist only in the deterministic harness.

The old H source and its 21-case suite remain preserved. The I suite maps all 21 cases to this contract. Obsolete failure-reproduction assertions become recovery assertions, and failed-Flush expectations retain all earnings. The unchanged H suite is also rerun against the H proposal as historical evidence.
