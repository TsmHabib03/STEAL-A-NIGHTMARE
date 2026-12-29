# Milestone 003.1A validation report

**Status · Superseded by implementation review · 2026-12-28**

This report records an earlier partial validation pass. Its temporary Studio fixture hooks and runner were removed during Milestone 003.2. The test claims below describe that historical source and must not be read as validation of the current source. Current source has no player-callable fixture grant or test-only remote.

## Infrastructure and scope

The codebase has one server ModuleScript, `CollectionService`, that currently owns profile state, plot allocation, starter hatch, pedestal actions, display creation, income and PlayerAdded/PlayerRemoving handling. `MockPersistence` is a module-local cloned-table adapter. `NightmareRemotes` contains only `Request` (RemoteFunction) and `StateChanged` (RemoteEvent). There are no separate PlayerData, Plot, Egg, Creature, Pedestal or Economy service modules. No TestEZ, Jest-Lua or existing spec framework was found. Studio MCP provides Play/Stop but no Start Server or client-count controls. The manual two-client procedure is in `tests/manual_multiplayer.md`.

Studio-only hooks were added to `CollectionService` for profile inspection, restoration, ordinary fixture creation/removal, fixture ownership and PlayerRemoving cleanup. Fixtures use an ordinary NM001 record with `Bound=false` and a `TEST_ONLY_` ID. MockPersistence accepts single-use load/save failure injection and exposes cloned test records. These hooks are not reachable through the production remotes. The fixture ID was visible in a state snapshot during testing, as expected for owned inventory, but no fixture-creation remote exists.

## Executed checks

| Test | Setup | Expected | Actual | Result and evidence |
| --- | --- | --- | --- | --- |
| Rojo build | `rojo build default.project.json` | Project builds | Built a temporary `.rbxlx` successfully | PASS · build output, 30,741 bytes |
| Hook availability | Studio Play server, require CollectionService | Studio-only hooks callable | Hooks were not present in stale synced source, then were synced via Studio script editor and callable | PASS after sync · server `execute_luau` |
| Fixture ownership | One Studio client, server creates ordinary fixture | Owned by current player, no coin grant | `TEST_ONLY_00000001_12314797418`, owner matched player, coins stayed 100 | PASS · server profile snapshot |
| Remote isolation | Inspect `NightmareRemotes` while fixture exists | No fixture creation remote | Only Request and StateChanged present | PASS · server hierarchy |
| Initial economy and hatch | Reset in-memory mock, one client hatches | 100 initial, spend once, one bound starter, retry denied | 100 → 0, one creature, duplicate denied | PASS · client RemoteFunction result |
| Inventory ID rejection | Request Place with fabricated IDs | Reject unknown and foreign fixture IDs | Both rejected as not in collection | PASS · client RemoteFunction result |
| Bound starter placement | Hatch starter, place slot 1 | Placement accepted and rate becomes 1/s | Accepted, slot 1, rate 1 | PASS · client result |
| Invalid request action | Prior regression test sent `SetCoins` | Reject client currency change | Rejected as unknown action | PASS · Milestone 003.1 evidence |
| Two-client isolation | No local-server control available | Independent profiles and plots | Could not start two clients | NOT RUN · no second client in Studio state |
| Ordinary placement/removal | Fixture available, but placement requires a second Play launch after fixture/profile setup | Place ordinary at slot 2, reject occupied/duplicate, remove once and restore inventory | Not completed end-to-end in this session | NOT RUN |
| Passive income stop and interval accounting | Needs placed ordinary creature and timed observation | Rate increments only while placed, stops after removal, no duplicate interval credit | Starter rate was observed. Ordinary income/removal timing not executed | NOT RUN |
| Lifecycle leave/rejoin | Requires second account/client and controlled profile identity | Release plot and preserve other player state; rejoin behavior recorded | Not executed; only one real player available | NOT RUN |
| Persistence failures | Hooks exist but failure cases were not executed against a disposable profile | Load/save failures preserve prior state and valid inventory | Not run. Mock storage is memory-only | NOT RUN |

## Test-hook security audit

### Files inspected

- `src/server/CollectionService.lua`
- `src/server/MockPersistence.lua`
- `src/server/NightmareServer.server.lua`
- `src/server/CreatureModel.lua`
- `src/shared/GameConfig.lua`
- `src/shared/CreatureDefinitions.lua`
- `src/client/NightmareClient.client.lua`
- `default.project.json`
- `tests/manual_multiplayer.md`
- This validation report and `docs/DECISION_LOG.md`
- Live Studio hierarchy and server/client remotes
- Saved `Place1.rbxl` and named 003.1A snapshot

### Findings and fixes

| Area | Audit result | Fix or remaining risk |
| --- | --- | --- |
| Ordinary-player access | Hook methods are members of a ModuleScript parented under ServerScriptService. The client cannot directly require/read that module, and no test method is called by a server connection handler. | No test-only RemoteEvent or RemoteFunction was found. The client RemoteFunction accepts only GetState, HatchStarter, Place and Remove. |
| Studio gating | All CollectionService test methods check `RunService:IsStudio()`. Mock test controls check Studio as well. | Studio gating is defense in depth, not a production authorization boundary. Keep hooks server-only and remove or isolate them before a public release. |
| TestReset | Initial implementation unconditionally cleared all mock records in a Studio server, including records for connected players. | Fixed. `MockPersistence.TestReset()` now refuses while any Player is connected. Actual Studio server check returned `false` with one player. This does not defend against an operator calling it after players leave but before a test run is complete, so use only an explicitly disposable Studio session. |
| Fixture persistence | Initial save path serialized the full in-memory profile, so a fixture could have entered MockPersistence on placement/income/departure. Normal profiles are memory-only today. | Fixed in source and live Studio. Save now filters fixture records and their placement slots from the cloned serialized record. Valid-profile loading also rejects `TEST_ONLY_` IDs and `TestFixture` markers. A server check confirmed fixture absent from the persisted mock record. |
| Fixture exposure and use | Fixture creation did not issue a remote, but the normal snapshot included fixtures and Place accepted any owned creature. | Fixed in source and live Studio. Snapshots omit fixtures, and normal Place explicitly rejects fixture-marked or prefixed IDs. Test hooks can inspect fixture ownership on the server. No client request can create one. |
| Fixture cleanup | OnPlayerRemoving removed fixtures from in-memory data before save, but a failure could leave a transient record in mock storage. TestRemoveFixture had no rollback and did not rebuild displays. | Fixed in source. Save filters fixture records even if cleanup is missed. TestRemoveFixture now snapshots state, rolls back on save failure and rebuilds displays. Studio injected-save test verified rejection and in-memory rollback. PlayerRemoving path is source-reviewed, but real departure was not simulated. |
| Mock failure injection | Failure counters were module-local to MockPersistence, not a production DataStore adapter. `TestFailNext` could still be called during a Studio session. | Kept local to the memory mock and Studio-gated. It now requires at least one connected Studio player. It cannot call or alter DataStoreService. No DataStore API was enabled or added. |
| Production persistence boundary | `NightmareServer` requires CollectionService, which requires MockPersistence. | The current prototype always uses MockPersistence, including non-Studio test deployments. This means profile data is not durable, and is a deployment blocker. No production adapter exists. Test failure counters are per-server memory only. |

### Actual audit validation

In a one-client Studio Play session, `TestReset` returned false. A test fixture was created and owned by the connected player. Its ID did not appear in the mock persistence record. A `TestFailNext("Save", 1)` injection made `TestRemoveFixture` return false and the in-memory fixture was restored, confirming rollback. The same injected-save scenario made `TestRestore` return false and the original in-memory profile was preserved. Studio Play was stopped, which discards Play-only state.

The live Remote hierarchy remained `Request` and `StateChanged` only. A textual scan for `TEST_ONLY_` found the prefix in CollectionService source only, and a Workspace hierarchy query after stopping Play found no fixture instances. Studio was in Edit mode at inspection. The saved production Workspace contains no temporary fixture instances. The final `Place1.rbxl` and `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` are local snapshots. The 003.1A snapshot was copied from the saved place after fixture-free Workspace verification. No older snapshot was overwritten.

## Defects, security and design limits

The audit found the TestReset safety gap, fixture serialization path and fixture visibility/use path described above. All three were addressed in source and the live Studio copy. The saved place was checked after stopping Play and contains no temporary test fixture instances. This review did not add gameplay features.

Although TestReset now refuses while players are connected, it remains destructive to the in-memory mock store if called in an empty Studio session. Test methods check `RunService:IsStudio()`, but that condition alone is not an authorization boundary for a published experience configured to allow Studio-like execution. They live in a server module and do not create RemoteFunctions. A future hardened layout should move test-only entry points to a `ServerStorage` test harness and inject the adapter into the service. A DataStore adapter can fit behind the current `Load`/`Save` call shape, but safe adoption still needs isolated keys/place, profile leases, retry/error policy, version migration, shutdown flushing and restart/concurrency testing. None are implemented here.

The income scheduler is shared, with one loop over active profiles every configured interval. PlayerAdded and PlayerRemoving use service-level connections. The current module does not expose deterministic elapsed-time settlement for unit tests. `onPlayerRemoving` saves once and releases displays/plot/maps, but idempotent concurrent leave/save behavior and rejoin recovery were not executed. No infinite loop per creature was found.

## Outstanding tests and next step

The Studio interface did not expose Start Server or a client count, and only one player was available. Two-client acceptance remains blocked until the manual Test-tab procedure runs. Ordinary placement/removal through the production client remote, exact interval income, real departure/rejoin, and a full persistence failure matrix remain open. The server test hook did verify remove rollback under an injected save failure. Do not claim multiplayer acceptance or enable production DataStore access until those results are recorded.
