# Technical architecture

**Revision 0.7 · Milestone 003.2 persistence source review. Mock adapter is active. Multi-client and durable persistence remain unverified.**

## Platform evidence

The links below point to official Roblox Creator Hub documentation. The project choices that follow are proposals. Recheck live documentation and Studio feature availability during implementation.

| Verified guidance | Design consequence |
| --- | --- |
| [Studio MCP](https://create.roblox.com/docs/studio/mcp) connects an AI client to an active Studio session | Identify the place and mode before using it. Inspect before editing |
| [Luau](https://create.roblox.com/docs/luau) is dynamically typed by default and supports [type checking](https://create.roblox.com/docs/luau/type-checking) | Prefer strict contracts, then independently validate network data at runtime |
| [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote) distinguish asynchronous one-way events from calls that wait for a result | Use correlated events for mutations. Keep blocking reads rare |
| [Client-server security](https://create.roblox.com/docs/scripting/security/client-server-boundary) requires server validation of context, types and values, plus rate limiting | Use one validation path for remotes and physical interaction prompts |
| [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) use server-side requests that can fail. UpdateAsync callbacks cannot yield | Serialize per-profile operations, catch failures and keep callbacks free of side effects |
| [Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing) discusses in-memory state, periodic saves, session locks and request ordering | Keep a single current writer and durable operation records |
| [Performance design](https://create.roblox.com/docs/performance-optimization/design) and [hardware testing](https://create.roblox.com/docs/performance-optimization/test-on-hardware) emphasize a real baseline device | Measure on a phone as well as checking aspect ratios in Studio |
| [Input Action System](https://create.roblox.com/docs/input/input-action-system) maps actions to device bindings. [Audio objects](https://create.roblox.com/docs/audio/objects) support directional and non-directional routes | Separate action intent from prompt glyphs and world cues from UI cues |

Studio best-practices guidance also recommends waiting for connected player presence before starting gameplay, using PreferredInput for prompt changes and evaluating Roblox Server Authority for movement. Validate these against the target Studio version before selecting settings. Server ownership of the economy and game rules is required regardless of physics configuration.

## Code and place boundaries

The local project maps only the three folders below and preserves unknown instances. No Workspace or terrain mapping. Rojo CLI validation cannot prove a plugin session is connected. Three empty .gitkeep files preserve the mapped source folders in Git. Rojo ignores those markers. Run `rojo sourcemap default.project.json --include-non-scripts` from the project root. Before a later approved sync, check for existing objects with the mapped names and review the proposed changes in a test copy.

| Local source | Configured Studio destination | Responsibility |
| --- | --- | --- |
| `src/server` | ServerScriptService / NightmareServer | Session lifecycle, services, private validation, draws and persistence |
| `src/shared` | ReplicatedStorage / NightmareShared | Public typed request schemas, result codes, immutable catalog views and presentation constants |
| `src/client` | StarterPlayer / StarterPlayerScripts / NightmareClient | HUD, input, inventory, shop, Dex, previews, local animation, audio and reconciliation |

Propose a dedicated ReplicatedStorage folder for remotes, ServerStorage for private templates and Workspace for authored room anchors and runtime displays. Keep authored map objects, asset imports and Studio settings outside the initial Rojo mount roots. Review mappings in a test copy before the first sync. Shared modules and replicated attributes are visible to clients. Keep private state and all economic writes server-side.

### Milestone 002 live Workspace graybox

The inspected Edit-session hierarchy is documented in the [Prototype 001 specification](PROTOTYPE_001_SPECIFICATION.md). It is rooted at Workspace.SAN_Prototype001_GrayboxCourtyard and contains three folders for the central market and spawn, six radial pathways, and six plots. The plot ring radius is 78 studs. Each base platform is 56 × 40 × 2 studs, each path is 14 × 36 studs, the courtyard is 70 × 70, the market footprint is 40 × 40, and the safe-zone marker is 30 × 30. Each plot has three pedestal-position markers and space for a future upgrade. No stands, return mats, gameplay scripts or runtime interactions were added. The existing SpawnLocation was moved to the safe zone. Baseplate geometry and the three Rojo-owned service folders were preserved. The graybox is not mapped by Rojo. It exists in the current unpublished Studio session and has not been saved to a local place file.

## Responsibilities and dependencies

| Owner | Sole responsibility | Collaborators |
| --- | --- | --- |
| ProfileService | Load, migrate, lease, serialize, checkpoint and close each profile | DataStoreService only behind a storage adapter |
| PlayerService | Readiness, tutorial transitions and teardown | ProfileService, BaseService and RaidService |
| BaseService | Room allocation, generations, slot occupancy and tier presentation | InventoryService for owned IDs, DisplayService for projections |
| InventoryService | Instance lifecycle, owner lookup, capacity, duplicate release and discovery | ProfileService transaction, catalog definitions |
| EconomyService | Elapsed-time settlement, rate changes and coin debits | Receives validated placement and transfer changes |
| EggService | Offer checks, server draw and purchase orchestration | EconomyService and InventoryService in one profile operation |
| ProgressionService | Tier eligibility, price and access gates | EconomyService and BaseService |
| ProtectionService | Grace, shields, cooldowns and eligibility | Server time and profile deadlines |
| RaidService | Claims, timed state transitions, defensive tags and delivery | BaseService, ProtectionService and EconomyService |
| Transfer coordinator | Durable ownership decision and idempotent reconciliation | ProfileService ordered queues and InventoryService |
| DisplayService | Rebuild public stand, carrier and alarm descriptions from authoritative state | No inventory writes |
| Network gateway | Request decoding, quotas, routing, scoped replies and snapshots | Calls service operations through a narrow interface |

These are logical boundaries. The Milestone 003 local slice currently implements `CollectionService`, `CreatureModel`, `MockPersistence`, shared `GameConfig` and `CreatureDefinitions`, plus `NightmareClient`. `CollectionService` stores live profiles in server tables and is the only current persistence caller. `MockPersistence` clones records in a module-local table keyed by numeric user ID, returns a missing-record signal and exposes Studio-only test controls. It resets when the server process ends. It is unsuitable for durable rejoin acceptance. The [Milestone 003.2 plan](MILESTONE_003_2_IMPLEMENTATION_PLAN.md) proposes a ProfileService boundary, conditional leases, per-profile ordered writes, migration, idempotency receipts and an isolated DataStore adapter. No DataStore adapter or calls have been implemented. No approved isolated cloud test target is in scope. Store, upgrades, raids and transfers remain disabled.

## Network contract

Use RemoteEvents for commands and separate results, plus a versioned state stream. The sender comes from Roblox. Every command carries a short request ID, session generation and relevant observed revision. The server supplies time, actual actor, permissions, prices, balances, rates, rolls, deadlines and outcomes.

| Intent | Client may identify | Additional checks |
| --- | --- | --- |
| BuyAndHatch | Offer ID, catalog revision | Stand, distance, line of sight, unlock, cap, balance, tutorial and pending operation |
| PlaceOrSwap / Store / Release | Owned instance ID, slot when needed, explicit release confirmation | Room, ownership, duplicate count, safety invariant, locks and layout revision |
| Upgrade | Expected next tier | Own board, distance, current tier, cost and no raid |
| StartSteal | Room generation, slot and observed occupant ID | Both sessions, target identity, protection, free participants, authoritative reach and visibility |
| Shield / Tag / Cancel | Relevant raid ID when applicable | Role, deadline, current state, proximity for tag and shield availability |
| Resync | Last received revision | Caller scope and bounded frequency |

1. Reject malformed and oversized payloads before world queries. Allowlist actions, exact fields and identifier forms. Bound strings, table depth and count. Require finite in-range integers where applicable. Reject arbitrary Instance references.
2. Apply per-player and per-action rate limits before expensive work. Coalesce repeated refreshes. Permit one pending financial action per player. Use a bounded recent-result cache keyed by sender, session and request, rejecting reuse with changed parameters.
3. Authorize again at commit time. Route proximity prompts through the same checks. Use authoritative movement and interaction volumes for reach and delivery. If fair movement validation cannot be established, keep competitive raids disabled pending testing.
4. Send a private result with request ID, outcome code, revision and changed fields. Publish only room, species, visible status and expiry to nearby observers. Never broadcast profiles, private balances or receipts. Drop stale updates, request a scoped snapshot on gaps and clear obsolete UI.
5. Prefer events for resync. If a RemoteFunction becomes necessary, restrict it to bounded, validated, rate-limited in-memory reads. Avoid server waits on clients, nested calls and slow storage work inside callbacks.

## Two critical flows

**Purchase.** The client previews public odds and submits the offer once. The server queues the request, settles accrued income, validates all constraints and stages one outcome and instance ID. Save debit, instance, discovery and the operation receipt together under one profile key. Do not draw, emit effects or allocate another ID inside a retryable update callback. On committed success, publish the private result and let the client reveal it. On ambiguous failure, resolve the stored receipt before allowing further spending.

**Raid.** Reserve participants in numeric user-ID order, the expected item revision, source slot and recipient capacity in a non-yielding transition. Revalidate the server-observed route, sessions, online status and protection at accepted delivery. Settle both rates and lock the disputed item. No network write is held open for the chase. The [rules](GAMEPLAY_SYSTEMS.md) define interruptions and deadline ordering.

## Permanent ownership protocol for review

**Constraint.** UpdateAsync is conditional on a single key. Two profile writes cannot establish an atomic exchange by themselves. Use a durable transfer record as the single decision for an in-flight item. Both profile inventories are recoverable projections while a transfer is pending. Never expose the item in two usable inventories.

1. **Identify.** At verified delivery assign a unique operation ID. Store a conditional Prepared record with immutable item ID, species, expected ownership epoch, from and to user IDs, session fencing tokens, slot, expiry and intended cooldowns. Replays must match the original operation. A crash before this record leaves ownership unchanged.
2. **Reserve durably.** Under ordered profile queues, conditionally mark the source item pending-out and reserve one pending-in space at the destination. Include the operation reference, expected profile generation and an idempotent receipt. Recheck the binding and previously captured eligibility. Exclude pending IDs from all placement, earnings and new transfers. Stamp successful preparations in the transfer record. No network call may run inside an UpdateAsync callback.
3. **Decide once.** Change Prepared to Committed only if both durable reservations are verified and still fenced, and the deadline is valid. Otherwise atomically choose Aborted when cancellation or expiry is confirmed. Both outcomes are terminal. A timeout alone never proves a write failed. A retry reads the authoritative decision first. A new session must resolve the old pending operation before replacing any reservation.
4. **Apply.** On commit, remove the source reference and pedestal, then install the same ID once in destination storage with owner changed and epoch advanced by one. On abort clear the destination reservation, restore the source and settle its paused eligible income. Apply outcome deadlines and receipts in the respective guarded profile writes. Replaying an earlier epoch cannot change a later transfer. Record each side's completion before retiring locks and notifying success.
5. **Recover.** Retry on startup for loaded profiles, on join, on close where possible and through a bounded pending-work sweep. For an unfinished Prepared operation, verify the durable markers, finish before expiry or transition to Aborted. A terminal record always wins over stale snapshots. If only one side was applied, finish the missing side under its current writer or an acquired recovery lease. Do not clear pending references on uncertain results. Quarantine conflicting records, show recovery status and escalate for review. Reconcile even if the other player is offline. Retain terminal decisions until both acknowledgments and the retry window are covered. Define retention and user data deletion for cross-user records before release.

**Required fault tests.** Interrupt before and after every write, retry each callback, reverse join order, lose a lease and replay an old delivery after a later transfer. Assert one usable owner on resolution, no spendable pending copy, no repeated income, no starter transfer and no success message before reconciliation. Block permanent raids if storage health or validation cannot meet these conditions.

## Profile lifecycle and recovery

The detailed proposed durable-persistence schema, current mutation inventory, failure semantics, fixture isolation and acceptance gates are in the [Milestone 003.2 implementation plan](MILESTONE_003_2_IMPLEMENTATION_PLAN.md). The following lifecycle and transfer sections remain architectural proposals. They are not evidence of an implementation or approval to access DataStoreService.

Propose one versioned record per numeric user ID under a fixed key such as `User_12345`. Preserve associated user IDs on writes. Agree on deletion and retention procedures before production. Keep diagnostic logs free of personal text.

| Persistent group | Fields and invariants |
| --- | --- |
| Header | Schema version, monotonic revision, lease token, lease expiry and writer generation |
| Player | Starter grant marker, tutorial milestone, coin subunits, tier and discovery set |
| Collection | Instance ID to species ID map and home slot to owned instance ID map. Unique references only |
| Timing | Absolute grace, protection and cooldown deadlines. No persisted income ticker |
| Recovery | Pending transfer references, ownership epochs, bounded recent operation receipts, result IDs, request fingerprint and last accepted sequence |

- **Load.** Acquire the lease with a conditional UpdateAsync. Initialize only a confirmed missing record. Reject an unexpired foreign lease. Migrate a copy stepwise, validate references, bounds and schema, and stop on unknown future versions. Preserve unreadable records for recovery.
- **Operate.** Use one ordered write queue per user. Renew the lease before expiry. Check the token, generation and expected revision on every write. No stale writer may replace a newer session. Reject old operation sequences even after individual receipts expire. Use monotonic time for active intervals and server wall time for persisted deadlines.
- **Save.** Commit starter grants, hatches, releases, layout changes, tutorial completion and upgrades before success acknowledgment. Stagger passive income and timer checkpoints with lease renewal, provisionally every 60 seconds, subject to request budgets. Mark protection changes dirty promptly. Never write per coin. Monitor remaining budget, queue age and retry counts.
- **Recover.** Wrap network calls in protected calls. Retry transient failures with capped exponential backoff and jitter. Keep a failed operation pending if its commit is uncertain. Reconcile using a conditional read/update against the current record, preserving a committed result. Freeze conflicting actions if the lease or persistence becomes unsafe. Show recovery status. Never substitute a default save on failure.
- **Close.** Stop commands, cancel undelivered raids, preserve resolving transfers, settle rates, drain pending changes and release the lease only after a successful guarded final write. Handle player removal and server shutdown idempotently within the available shutdown window. If finalization fails, let the lease expire and recover from the last valid record.

**Residual risk.** A crash can lose passive income or ordinary cooldown changes between checkpoints. Commit loss protection and success cooldowns with transfer receipts. Unknown outcomes can temporarily block profiles. The recovery protocol is an untested design. Exercise it first against a fault-injectable storage adapter, then in an approved isolated experience. An unpublished Baseplate alone cannot establish live DataStore durability.

## Scale and observability

At the proposed cap, six rooms have 18 pedestal positions and up to three concurrent disjoint raids. Move the representation between stand and carrier. Avoid extra moving physics rigs. Recompute rates on change, drive expiries from a shared scheduler, interpolate counters locally and send corrections on meaningful changes. Limit distant effects and idle animation. Record aggregate service latency, queue depth, save outcomes, rejection reasons, frame time, memory and network traffic during tests. See the [roadmap](DEVELOPMENT_ROADMAP.md) for acceptance gates.

## Milestone 003.1 validation record

The slot-1 guard regression was corrected in Milestone 003.1. For 003.1A, `CollectionService` gained Studio-guarded fixture/profile hooks and `MockPersistence` gained Studio failure injection. The methods are server-only and are not exposed through `NightmareRemotes`. One fixture ID and owner were observed, with no coin change. A reset test profile verified the 100-coin initial balance, one 100-coin hatch, duplicate rejection, invalid creature ID rejection and bound starter placement. The two-client and full ordinary placement/removal matrix remain unexecuted. See the [003.1A validation report](MILESTONE_003_1A_VALIDATION_REPORT.md).

The shared income loop is one scheduler, not a loop per creature. It iterates loaded player profiles once per second and calls the adapter per active player. PlayerAdded and PlayerRemoving use service-level connections. No per-player event connections are created. Character respawns are not handled specially. Plot teardown clears three possible displays and owner attributes. Same-server reconnect with module-memory state was not tested. Test-only fixture cleanup exists as a server-module hook and test profiles must be restored before ending a run.

## Milestone 003.2 status

Planning only. Persistence remains the session-memory `MockPersistence` adapter. DataStoreService is unused. Durable schema migration, leases, retries, ambiguous-result reconciliation, shutdown draining, and restart/multiplayer persistence tests are not implemented or accepted. The implementation plan identifies the current one-second income write cadence and hatch idempotency as required redesigns before durable persistence.

## Workspace graybox as built · Milestone 002.1

The live courtyard is under Workspace.SAN_Prototype001_GrayboxCourtyard, outside Rojo-managed paths. It contains six radial routes, six plot folders, 18 pedestal markers, six centered 20-stud entrance openings and a central market/spawn zone. The root Baseplate is preserved. Route widths are 14 studs, with lengths 26 studs for plots 01 and 04 and approximately 20.59 studs for the remaining plots. Sign parts are positioned off the route centerlines. The Milestone 002.1 snapshot is `STEAL-A-NIGHTMARE-Prototype-001.rbxl`. The current Studio place with Milestone 003 scripts is `Place1.rbxl`.

## Current local persistence implementation · 2026-12-29

The earlier prototype limitations in this document describe the historical baseline. Current root source now includes exception-safe profile queues, pending transaction reconciliation, immutable operation receipts, explicit receipt migration, a same-key income journal and bounded gameplay income scheduling. CollectionService uses PersistenceLifecycleService to own scheduling and departure/shutdown ordering. Pending earnings are shown separately from spendable coins.

The Mock uses the shared adapter contract and remains volatile. DataStore connection stays lazy and StorageConfig selects Mock. Local acceptance and simulated separate-process recovery passed. Durable backend behavior, multi-server correctness, actual budgets and cross-profile transfers remain unaccepted. See the [repair report](ASSIGNMENT_006_12_PERSISTENCE_REPAIR_REPORT.md) for the exact limits, source files and backend gate.
