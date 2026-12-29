# Isolated 006.4 persistence contract

**Unpromoted and acceptance-blocked.** Root source and protected places are unchanged. This directory extends Recovery0061I and contains no selected production configuration.

## Ownership and write rules

- Acquire atomically obtains or renews a nested Writer containing Token, Generation and LeaseExpiresAt. Active foreign writers conflict. A fresh token can acquire an expired or released record with local generation one.
- Token plus Generation is the writer identity. Generation is scoped to its unique token. It is not a globally increasing fencing number. Atomic token replacement fences the old identity. Token uniqueness remains an operational assumption.
- Update requires the active identity, an unexpired lease and exact expected gameplay revision. It preserves nested Writer and advances gameplay revision by one. Callbacks clone their inputs, cannot yield and have no external side effects.
- Release preserves a released Writer tombstone with expiry zero. Repeating Release for that identity succeeds until another writer takes over. Update and Acquire cannot revive a released identity. After takeover, old Release conflicts without affecting the new owner.
- Legacy root LeaseToken, Generation and LeaseExpiresAt ownership fields are decoded only at the adapter boundary and removed on the next successful callback. Gameplay and receipts are preserved. This does not migrate legacy transaction receipt strings.
- Every successful callback returns existing user IDs and metadata. New positive-user records associate their numeric user ID. Tests use negative synthetic IDs.
- Committed includes the authoritative resulting record. Conflict means a conditional check rejected the operation. Unknown includes an exception that may follow a side effect. ProfileService reconciles through guarded Acquire using UpdateAsync. It never relies on cached GetAsync to prove failure.
- The adapter's optional Store and Now dependencies permit offline contract tests. Default Connect remains lazy. No test obtains a real DataStore handle.

## Lifecycle rules

Load retains an acquisition identity across ambiguous retries. Shutdown and Close cancel pending acquisitions before draining. Every yielding Acquire and retry pause is followed by a cancellation check. A cancelled completion releases its identity before it can publish a ready profile. Failed cleanup remains tracked for an explicit retry.

Shutdown returns false with PendingLoads while acquisition or cleanup remains outstanding. It fences every loaded profile before any yielding drain. A true result means the tracked loads, profiles and leases have drained. The unchanged historical P10 expects immediate success while Acquire is held. That assertion remains failing and is documented as a contract conflict. New tests assert truthful pending status, cancelled publication, lease cleanup and eventual successful shutdown.

Close during Load reports PendingLoad. Callers must retry cleanup or inspect Shutdown. Production callers currently ignore these results and have not been modified.

## Accounting and receipt invariants inherited from I

1. Queue cleanup releases ownership on normal return and caught exceptions. Reentrant operations reject. Waiting callers have a finite queue deadline.
2. Pending descriptors fix expected revision, proposed gameplay and accepted income at snapshot. Unresolved writes block independent commits.
3. A confirmed committed revision is applied once. Matching gameplay includes all existing receipts and excludes storage ownership fields.
4. Income after the snapshot stays live and dirty after successful application. Failed Flush never subtracts income. Failed gameplay transforms cannot partially grant or debit.
5. Structured receipts replay matching fingerprints before invoking a transform. Changed fingerprints conflict. Prior receipts cannot be overwritten. At 64 receipts, new structured operations fail closed. Existing receipts are retained and replayable.

## Unresolved requirements

AddIncome true acknowledges only a memory change. Durability begins after confirmed commit or reconciliation. An interruption before that point can lose income. P24 deliberately remains failing. No additional currency is granted to hide that loss.

Strict preservation of acknowledged income needs a durable acknowledgement protocol that also works while a gameplay write is held. Blocking AddIncome on that same queue would deadlock existing concurrency cases. A possible future same-key journal needs stable income-batch IDs, an atomic applied watermark, overlap handling, ambiguous retry recovery, bounded retention, lease fencing and budget validation. None is implemented or claimed here.

Legacy string receipts contain no fingerprint or revision. Generic translation would assert information that was never stored. J06 deliberately remains failing. A future action-specific migration must verify the original hatch marker, bound creature identity, operation namespace and result before replay. Arbitrary legacy strings fail closed.

This offline adapter model cannot establish cloud serialization, request budgets, distributed timing, process-loss durability, lease-renewal scheduling or integration with actual CollectionService lifecycle callers.
