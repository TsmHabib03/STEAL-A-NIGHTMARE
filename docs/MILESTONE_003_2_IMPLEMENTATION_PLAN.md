# Milestone 003.2 · Durable player persistence implementation plan

**Status · Drafted 2026-12-28 · Review found implementation mismatch · No DataStore access**

This plan describes a future replacement for `MockPersistence`. It does not authorize DataStore calls, an isolated cloud test, publishing, gameplay work or transfer implementation. Keep the adapter in mock mode until a separate implementation approval names an isolated experience and acceptance environment.

## Current implementation inspected

The live implementation is `src/server/ProfileService.lua`, which serializes per-player mutations and calls an adapter selected by `src/server/StorageConfig.lua`. `MockPersistence` stores cloned records in a module-local table keyed by numeric user ID. It does not persist across server processes. `DataStoreAdapter` is implemented but remains unselected. During cleanup, an invalid duplicate local in the mock adapter was identified and fixed before the final Rojo build. Temporary Studio inspection and fixture methods were removed. The included `tests/persistence_smoke.server.lua` is stale and must not be mounted or treated as passing evidence because it refers to removed methods.

The earlier description of profile writes as simple Save/rollback calls is superseded by the present `ProfileService`, which validates cloned records, serializes mutations, conditionally commits revisions and reconciles ambiguous results through the selected adapter. The mock adapter implements the same interface in process memory. The smoke test cannot run as written because its test-only adapter methods have been removed. It must be rewritten in a test-only harness before any persistence-matrix claims are made. The configured `DataStoreAdapter` has not been tested against an isolated Roblox experience.

## Profile schema proposal

Keep one profile key per numeric `UserId`, for example `SAN_Profile_v1/User_12345`. Key namespacing and the exact DataStore name must be fixed before implementation and must never point at live player data during testing.

```lua
{
  SchemaVersion = 1,
  Revision = 0,                 -- monotonically increasing committed profile revision
  Writer = {
    Token = "opaque-session-token",
    Generation = 1,
    LeaseExpiresAt = 0,         -- UTC epoch seconds for cross-server comparison
  },
  Coins = 100,                  -- integer Dream Coins; no fractional subunits in current design
  StarterEggAvailable = true,
  StarterHatched = false,
  Creatures = {
    ["stable-instance-id"] = {
      SpeciesId = "NM001",
      Bound = true,
      OwnershipEpoch = 0,
      PendingTransferId = nil,  -- reserved for future recovery protocol
    },
  },
  Placements = { [1] = "stable-instance-id" },
  Plot = {
    UpgradeTier = 0,
    SuggestedSlots = {},       -- logical slot intentions only, never physical plot number
  },
  TutorialMilestone = "...",
  Discoveries = {},
  Deadlines = {},              -- absolute server-time deadlines only when a designed system needs them
  Receipts = {},               -- bounded idempotency receipts for accepted economic mutations
}
```

Current live fields are `SchemaVersion`, `Coins`, `StarterEggAvailable`, `StarterHatched`, `Creatures`, `Placements` and `Revision`. Current plot allocation is server-session state (`playerPlots`, `plotOwners`) and is not persistent. The first persistence release should not persist a physical plot number. `UpgradeTier`, suggested placement slots, tutorial state, discovery, deadlines and receipts are future-compatible groups, not current gameplay fields. Include a field only when an implemented system has a clear invariant and migration.

Validation must check integral nonnegative coins, supported schema, bounded collection size, supported species, valid stable IDs, unique ownership references, each placement referencing an owned creature at most once, slot range 1–3, starter uniqueness/binding and starter hatch/grant consistency. Unknown future schemas and invalid references must be quarantined for recovery, never converted to a blank default.

## Persistent mutation inventory

| Operation | Current write site | Durable rule for Milestone 003.2 |
| --- | --- | --- |
| First profile creation and starter grant | `onPlayerAdded`, `makeDefaultProfile` | Conditional create only after a confirmed missing key and successful lease acquisition. Persist the one-time grant marker with the profile. |
| Starter hatch and 100-coin debit | `handleRequest` / `HatchStarter` | One atomic profile update containing debit, grant consumption, unique creature ID, bound marker, revision and operation receipt. Return success only after confirmed commit or receipt reconciliation. |
| Creature placement | `handleRequest` / `Place` | Persist placement reference, revision and receipt. Ownership stays unchanged. Rebuild display only after commit. |
| Creature removal | `handleRequest` / `Remove` | Persist cleared slot and revision before acknowledging. Bound starter cannot be removed. |
| Passive income | shared scheduler | Prefer one batched checkpoint per profile, not one write per coin. Define last-settled active time and checkpoint interval, settle under the profile queue, and explicitly accept a bounded crash-loss window. Never award offline time. |
| Profile teardown | `onPlayerRemoving` | Stop new mutations, drain queued work, perform guarded final update, then release lease. If the save fails, retain the lease until expiry and recover from last committed data. |
| Test fixture creation/removal/restore | Studio hooks | Never enter production data. Remove hooks from production adapter dependency and source, or make test harness use a separately injected in-memory adapter and test-only IDs. |
| Future transfer | not implemented | Use a separate durable coordinator record and conditional two-profile reservations. See transaction proposal below. |

There is no current player-facing upgrade, ordinary egg purchase, steal, trade or release mutation. Do not add schema fields solely to imply these features exist.

## Proposed implementation architecture

1. Extract a `ProfileService` as the sole owner of loaded profile objects, validation, migration, readiness, session lease and ordered mutations. Gameplay services call typed ProfileService operations rather than mutating raw profile tables or calling storage directly.
2. Define a storage adapter contract `Load/Acquire`, conditional update, and release results with explicit outcomes such as `Committed`, `Conflict`, `Unavailable`, `InvalidRecord` and `Unknown`. Keep the current mock adapter as the default injected dependency. Add a separately named DataStore adapter only in the approved implementation phase.
3. Use `DataStoreService:GetDataStore(...)` on the server. Acquire a lease with `UpdateAsync` on the user's profile key. The transform callback must be deterministic, non-yielding and free of remote calls, logging side effects, random ID generation or mutations outside the returned copy. Use cancellation-safe results from the callback rather than assuming a timeout means no write occurred.
4. Serialize all operations per user with one ordered queue/mutex. Each write verifies lease token, writer generation and expected revision. A newer session cannot silently overwrite an older session's committed revision. Renew leases before expiry with jitter and a safety margin. Reject gameplay mutations while profile state is loading, conflicted or unsafe.
5. Run mutations as pure transformations over a validated copy. Assign stable IDs and operation IDs before retryable callbacks. Include an idempotency receipt with action kind, canonical request fingerprint, result and committed revision. On retry, return the prior result for a matching receipt and reject reuse with different parameters.
6. Migrate copies stepwise from `SchemaVersion` to the current version. Validate before and after each migration. Commit migration conditionally under the lease. Preserve original payload or a recovery copy on invalid data, unsupported future version or failed migration. Never interpret a failed read as a missing record.
7. Keep runtime displays and plot assignment as projections. Rebuild displays only after loaded data is validated. Allocate a free physical plot independently on each server and restore logical pedestal slots into that plot.

## Load, write, retry and failure behavior

### Load and lease

- Wait for player presence and character setup as currently required, then queue profile acquisition before marking the player Ready or allocating a durable mutation path.
- `UpdateAsync` reads the record and conditionally acquires an absent or expired lease. An unexpired foreign lease means the profile is busy. Do not kick-and-create a default profile on storage errors or lock conflicts.
- On confirmed absence, create a fresh schema with starter grant exactly once in the same conditional operation. Distinguish absence from throttling, timeout, permission failure and malformed data.
- On load timeout, reconcile with a fresh guarded read/update. If the result is still unknown, keep the player in a recoverable loading/error state and block writes.
- Validate and migrate before exposing profile contents. Restore only owned creatures and valid placements, never a physical plot index.

### Writes and retries

- Wrap each DataStore call in `pcall` and classify the error. Retry only transient throttling/service failures with capped exponential backoff and jitter. Apply a finite retry/time budget and expose a clear recoverable status when exhausted.
- Re-run an UpdateAsync transform only when it is pure and safe to repeat. IDs, random draws, receipts and user-visible effects are staged outside the transform. Never use a blind `SetAsync` overwrite.
- If a request times out after a possible commit, read the receipt and current revision before retrying or telling the client it failed. Do not roll the in-memory profile backward until the durable outcome is known.
- A permanent validation or schema error enters a quarantine/recovery path. Do not reset to defaults. A lease conflict prevents writes until resolved.
- Commit hatch, debit, placement and removal before acknowledging success. On a definitely uncommitted failure, leave the old authoritative state and safely allow retry. On unknown outcome, block conflicting actions until reconciliation.

### Checkpoints and player leave

- Serialize income settlement and all gameplay mutations through the same per-profile queue. Choose and document a checkpoint interval based on request budget, accepted maximum lost active income and server crash behavior. No per-second DataStore writes.
- Track dirty state and last durable revision. Coalesce compatible non-economic metadata changes. Keep purchase/hatch and other discrete value-changing operations immediately durable.
- On leave, mark the profile Closing, reject new writes, stop income settlement, cancel transient interactions, drain the queue, save final dirty state conditionally, then release the lease. Make the sequence idempotent.
- On server shutdown, stop accepting work and drain within the platform shutdown window. If a final save cannot be confirmed, do not pretend it succeeded or release a lease in a way that invites concurrent writers. Lease expiry and next-session reconciliation are the fallback.

## Preventing duplicate ownership and data loss

- A creature instance has one stable ID. Every profile validation checks no duplicate IDs within the owned map, no duplicate slot reference and no placement without ownership. Server operations check that the caller's loaded profile owns the exact ID.
- Store ownership and placement in the same profile key. A placement is a reference to an owned ID, not a second creature record. Displays are disposable projections and never grant ownership.
- Use one writer lease and generation per profile, plus expected revision checks on every accepted mutation. This prevents two live servers from both accepting ownership-changing writes for the same profile.
- Every accepted discrete mutation has a bounded, expiring receipt long enough to cover client retry and server recovery. Receipts are pruned only after the idempotency window. Never generate a second hatch creature when retrying an already committed hatch.
- Save transformations preserve unrelated fields and reject malformed records. Test backups and recovery tooling against schema versions before any production migration.
- Pending transfer IDs are excluded from normal inventory, placement, income and all other use until the transfer coordinator resolves them.

## Future player-to-player transfer recovery design

No stealing or trading is implemented in this milestone. A later transfer must use a coordinator record because two profile keys cannot be updated atomically. Proposed key `SAN_Transfer_v1/<operationId>` has immutable source/destination IDs, creature ID and species, expected ownership epoch, source/destination writer generations, creation/deadline times, and a terminal decision `Prepared`, `Committed` or `Aborted` plus per-side application receipts.

1. Under each player's serialized queue, validate the same online/session/protection rules defined by gameplay, source ownership and binding, destination capacity, and both leases. Assign the operation ID before retries.
2. Create Prepared conditionally. Reserve source pending-out and destination pending-in space with matching operation references and expected revisions. A pending creature cannot earn, be placed, be transferred again or appear as usable inventory.
3. Decide once. Commit only when both reservations are verified under current fencing tokens. Otherwise write a terminal abort only when it is safe to restore the source. A timeout is not proof of failure. All retries first read the coordinator decision.
4. Apply the terminal decision idempotently to both profiles, recording each side's receipt before removing pending locks. On commit, remove source ownership and add the identical ID to destination with ownership epoch incremented. On abort, restore source and clear destination reservation. Never expose a success result until both projections are reconciled.
5. On join/startup, resolve pending operations before enabling affected inventory. A bounded sweeper retries incomplete applications. If the decision or either profile cannot be proven, quarantine the item/profile and block further transfers instead of guessing.

Required fault matrix: interrupt before/after coordinator creation, each reservation, terminal decision and each profile application; duplicate/reordered retries; lease expiry; simultaneous destination/source rejoin; capacity change; one side offline; old operation replay after a later epoch. Assert eventual one-owner resolution, no duplicate income, no use of pending items and no success notification before both sides reconcile. The coordinator's retention, privacy/deletion and operational repair process need separate approval.

## Test-fixture isolation

The current test hooks are members of `CollectionService` and `MockPersistence`, although they are server-only and Studio-gated. `IsStudio()` alone must not be considered a sufficient production boundary. Before implementing DataStore persistence:

- Move test controls into a server-only test harness under `ServerStorage` or a non-production test project, not the Rojo production tree.
- Inject an adapter into ProfileService at construction. Production composition selects DataStore only after explicit configuration and approval. Test composition selects a distinct in-memory adapter with an isolated namespace.
- Make `TestReset` operate only on that disposable test adapter and require zero loaded profiles. Do not expose test operations through remotes or public ModuleScripts.
- Reject fixture markers and `TEST_ONLY_` IDs from production schema validation and serialization. Add tests proving they never reach any production store adapter, even after placement, income checkpoint, restore or player removal.
- Keep production access disabled in Studio by default. Test DataStore behavior only in an approved isolated experience with separate store/key names and clearly disposable test user IDs.

## Multiplayer and persistence validation gates

Do not claim Milestone 003.2 acceptance until all applicable checks pass with recorded build, server/client count and evidence:

1. Two simultaneous sessions for one user cannot both acquire or write a profile. Stale lease/generation/revision writes are rejected. A new server recovers after lease expiry without overwriting committed data.
2. Two or more users load isolated balances, creatures, placements and receipts. Concurrent hatch attempts for one user commit one debit and one creature. Cross-player IDs are rejected.
3. Restart/rejoin restores committed coin balance, starter entitlement/hatch state, stable IDs, binding and placements into a different physical plot. No duplicate starter grant or creature appears.
4. Inject missing key, corrupt record, unknown schema, migration error, throttling, unavailable service, definite write failure, timeout after possible commit and lease conflict. Verify no failed read becomes a default save, no acknowledged purchase is lost and ambiguous operations reconcile by receipt.
5. Test player leave and server shutdown while each mutation and checkpoint is queued. Confirm queue drains or leaves a recoverable lease, and repeated cleanup is harmless.
6. Compare many short active-income intervals to a long interval, verify no offline income, and measure the documented worst-case crash-loss window. Confirm DataStore request budget and checkpoint cadence at 1, 2 and 6 players.
7. Run existing gameplay regressions and test fixture isolation against both mock and isolated DataStore adapters. Verify production remotes expose no test actions.
8. Before any future transfer implementation, separately execute the full transfer fault matrix above. This plan does not grant transfer implementation or multiplayer-stealing acceptance.

## Risks and unresolved decisions

- There is no approved isolated Roblox experience or cloud test target in the current task. Real DataStore durability, leases and restart behavior cannot be validated here.
- The current one-second income loop writes on every active second. The implementation must redesign persistence cadence and define acceptable earned-coin loss on server crash without changing player-facing economics silently.
- Current hatch has no operation ID/receipt. Durable implementation must add idempotency before enabling retries or handling lost responses.
- The current one-key profile model does not support atomic cross-user ownership transfer. Future transfer recovery is a separate subsystem and scope.
- DataStore budgets, lease duration, renewal cadence, shutdown window, receipt retention, migration recovery and operational quarantine procedure require verification against current Roblox guidance and isolated tests.
- The saved snapshots and current Studio place are not to be changed as part of this planning task.

## Approval boundary

This document is a proposed technical plan only. Before implementation, obtain approval for a narrowly scoped milestone naming the adapter, schema version, isolated experience/store namespace, test users, rollout/rollback procedure and acceptance matrix. DataStore enablement, publishing, stealing and trading remain separately gated.
