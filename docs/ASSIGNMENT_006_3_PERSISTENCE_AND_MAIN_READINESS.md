# Assignment 006.3 — Persistence and main project readiness

**Executive verdict — BLOCKED**

Reviewed on 29 December 2026. The isolated I accounting suite still passes. Broader persistence acceptance and actual adapter compatibility fail reproducibly. Durable persistence, crash-safe acknowledged income and production economy integration are incomplete.

The safe changes in this assignment are limited to three root presentation scripts, a deterministic acceptance harness, documentation and evidence. FULLMAP, both economy backups, persistence implementations, adapters and configuration remain unpromoted and unchanged by this assignment. No Roblox publishing, upload or live DataStore access occurred.

## 1. Repository recovery and scope

The initial repository was clean on main, tracking origin/main at `552deba4cc4e4515c4d002aa054579ff891e0488`. The existing remote is [TsmHabib03/STEAL-A-NIGHTMARE](https://github.com/TsmHabib03/STEAL-A-NIGHTMARE). The advertised remote main and default HEAD matched. The [before-change inventory](evidence/assignment0063-baseline.json) records SHA-256 and byte counts for all 381 tracked files.

Read the README, decision log, roadmap, Prototype 001 specification, relevant architecture and persistence plan, 006.1R final report, H/I/J reports, 006.2/006.2R visual reports and 007.1 consolidation/reconciliation. Inspected root Rojo ownership, both root persistence adapters, root and I ProfileService, CollectionService request/lifecycle paths, approved asset sources and existing fixtures.

The assignment's attribution of 50 passing deterministic cases to 006.2 is inaccurate. Those results belong to [006.1R-I](ASSIGNMENT_006_1R_I_TRANSACTION_RECOVERY.md). 006.2 concerns visual QA. [J](ASSIGNMENT_006_1R_J_INTEGRATION_READINESS.md) remained compatibility-blocked before this work and remains blocked after repetition.

The authoritative scene is [FULLMAP](../Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl). Root default.project.json owns gameplay code, without restoring imported assets or the authored map in a source-only build. Approved Blender and exported files were reused. No repository, independent project root, replacement baseplate, model or animation was created. Minimal generated test compositions and the FULLMAP copy live under ignored `scratch/assignment0063-9424d3454a38443890c3cf7d5ba9d27e`.

### Concurrent local work preserved

During the assignment, `Assignment006_2/Dreamyard-006_2-QA.rbxl` changed outside this work. `docs/ASSIGNMENT_007_FORGOTTEN_DREAMYARD_VISUAL_AUDIT.md` and later `docs/evidence/assignment007/` appeared. Their contents were not adopted, reverted, staged or committed by this assignment. The QA file changed from baseline SHA-256 `4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666` to `AF98F50B22B453BD3AB69A256D914D1A273A9D454A1AB0A14DD7488B0A719F9A` at verification. This is a disclosed concurrent integrity difference. A global unchanged-snapshots or clean-worktree claim would be inaccurate.

Another owner-open Studio exposed FULLMAP in Edit with root ProfileService and approved presentation. That live state differs from the saved protected FULLMAP, which contains the older isolated accounting proposal. It was inspected read-only. This assignment did not save, sync, close or Play that owner-open main window. Its unsaved contents are outside the Git checkpoint.

## 2. Approved asset verification

[Read-only Blender/FBX evidence](evidence/assignment0063-approved-assets.json) was collected with existing Blender 5.3.1 in background mode. The inspector opened source blend files and imported existing FBX files in memory, then rehashed the inputs. All four input files remained identical. No asset was saved, exported, regenerated or uploaded.

| Asset | Source and export observations | Existing Studio reference |
| --- | --- | --- |
| Tucklet v003 | 1,296 vertices, 2,572 triangles, Cotton UV and packed 512-square atlas. Root, Puff, Corner_L, Corner_R and Carry bones. Four deform groups. Blend action frames 1–97 at 24 fps. FBX import frames 2–98, retaining the 96-frame duration | ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003. Mesh `73096187330320`, texture `107858757891066` |
| Nightmare Egg v001 | 722 vertices, 1,440 triangles, Cotton UV and packed corrected 512-square atlas. Static mesh without rig/action. Dimensions 2.4 × 3 × 2.4 | ReplicatedStorage.NightmareAssets.Eggs.StarterEgg_v001. Mesh `96823394549053`, texture `102459974985872` |

Approved [Tucklet front](../assets/monsters/NM001_Tucklet_v003/Front.png) and [Egg front](../assets/eggs/Nightmare_Egg_v001/Front.png) were viewed and compared with the runtime views. Tucklet's triangular purple quilted silhouette and crossed button eyes are present. Egg's periwinkle fabric, seam and emblem are visible in the small preview. Small HUD imagery does not establish close-up texture quality on a phone.

### Cause of the visual discrepancy

The root CreatureModel factory constructed block placeholder parts. Root CollectionService used its placeholder lift of 1.45 studs above the pedestal. Root client lacked the approved Egg preview. The saved Economy and saved FULLMAP already contained the approved-template presentation paths. The newer economy auto-recovery contained the old root presentation scripts. Opening or syncing these distinct versions can therefore produce different visuals while the approved asset files themselves remain intact.

[Economy Edit inspection](evidence/assignment0063-economyEdit-inspection.json) found the approved mesh/texture references, correct dimensions and all five Tucklet bones. A reference ID alone was not counted as rendered acceptance. [Main live Edit inspection](evidence/assignment0063-mainEdit-inspection.json) records the separate live-source divergence.

### Scoped presentation correction

| Root file modified | Exact behavior changed |
| --- | --- |
| [CreatureModel.lua](../src/server/CreatureModel.lua) | Reuse the reviewed isolated approved-template clone path. Retain rig/bones. Anchor display parts and disable collision/touch. Return nil with a warning when the stored template is missing or invalid. Remove the block factory |
| [CollectionService.lua](../src/server/CollectionService.lua) | Five-line display-only diff. Handle a nil model, use the approved bottom-center pivot at marker top and remove the 1.45-stud placeholder lift |
| [NightmareClient.client.lua](../src/client/NightmareClient.client.lua) | Reuse the approved Egg ViewportFrame preview. Hide its entire row after hatch. Retain existing hatch request behavior |

No transaction, lifecycle, receipt, currency, balance or adapter code was changed. The normalized source of all three modules exactly matches the saved FULLMAP copy tested below, as recorded in [source comparison](evidence/assignment0063-display-source-comparison.json). Newline conventions were preserved. Root Rojo build passes. Templates must still exist in a Studio scene for this presentation to render. Building root source alone does not supply those templates.

### Disposable FULLMAP Play verification

Before opening, the generated local FULLMAP copy matched protected disk SHA-256. It had PlaceId zero, Mock selected, the authored map and approved templates. Its older embedded accounting proposal was left intact. The Play result establishes behavior of that saved scene with its own persistence version. Root persistence has separate component results below.

- Join produced a ready profile at 100 coins, revision 0, Starter Egg available and Plot_01.
- Client Request InvokeServer HatchStarter returned success, 0 coins, revision 1 and exactly one bound NM001 creature. This was a real client-to-server request, invoked by a diagnostic command. Physical button/touch input was not exercised.
- Client Place on slot 1 returned success, revision 2, one bound placement and rate 1.
- The display measured 4.980000 × 3.010000 × 3.406788 studs. All five bones survived cloning. Mesh and texture references match the approved template.
- Model bottom Y and marker top Y were both 2.0, with zero measured gap. The display was anchored and non-collidable.
- Income rose from 0 to 47 in the captured state. HUD read 47 and +1/s, listed the bound creature on pedestal 1 and disabled removal. The Egg row was hidden.
- Remove slot 1 was rejected with the bound-starter message. Ownership remained one creature on slot 1.
- Focused factory checks passed for cloning, CreatureId, all five bones and collision flags. Temporarily hiding the template in runtime returned nil. The template name was restored. All such controls were confined to the disposable runtime.
- A new Play session returned 100 coins, no creatures and revision 0. The mock store had disappeared. This is a durability failure boundary, with no claim of successful real reconnect persistence.

The first screen capture showed a blank world and preview while the test window was inactive. Asset fetch status was None. A computer-use inspection found the scene rendering after the disposable window was brought into view. A fresh capture then showed the textured Tucklet. On the next Play, Egg mesh and texture fetch statuses were Success and its preview rendered, while the inactive/minimized world's capture was blank again. Window activation later reported user input and a minimized window. Further focus retries were stopped. These observations limit the captures and do not establish a map or asset defect. No rendering setting was changed.

![Approved Tucklet rendered on its pedestal](evidence/assignment0063-tucklet-clear.jpg)

Tucklet capture uses a temporary camera at (15, 6.3, −70), looking at (15, 3.5, −82). The avatar was moved aside only in the disposable runtime to expose the mesh. Scene lighting is unchanged. This camera view verifies presentation and grounding, with no animation acceptance.

![Existing Egg preview after successful content fetch](evidence/assignment0063-egg-rendered.jpg)

The Egg preview is visible at the left of the hatch button. The blank world in this capture is retained as an explicit capture limitation. [Initial blank preview capture](evidence/assignment0063-egg-before-hatch.jpg) records the earlier state. The client viewport reported 1200 × 594.4. Phone, touch, low-end-device and multiplayer rendering remain untested.

### Animation blocker

The approved source and FBX retain the idle action. The inspected Studio scenes contain no Animation object or usable published AnimationId, and the placed model had no playing tracks. A local keyframe save from earlier reports does not establish runtime playback. No animation was regenerated or uploaded. Resolve an existing authorized animation reference and test playback separately before calling asset integration complete.

## 3. Persistence architecture and root causes

### Current root implementation

Root initializes defaults through its selected in-memory MockPersistence. Acquire clones the stored record, strips Writer from live data and records token/generation. Mutate stages a clone, invokes its transform and commits under a per-Player boolean queue. Get exposes a mutable live table. AddIncome increments the live balance and income counter. Flush snapshots dirty state and calls commit. Close marks Closing, waits for ownership, checkpoints dirty data and releases the writer. Shutdown closes only profiles present in its initial enumeration.

The central debit defect remains in commit. It derives income with max(0, liveCoins − proposedCoins). A 100-coin debit from 100 to 0 is consequently counted as 100 earned income and credited back into the live record, while storage contains 0. P23 reproduces exactly live 100/stored 0 after success.

Failed Flush subtracts the whole IncomeSinceCheckpoint counter and clears Dirty. Income accrued before and during its yielding write can be removed. P04 and P21 retain only 100 where 113 is required. A later retry cannot restore discarded earnings. Queue release is also unprotected against thrown transforms/adapters, and waiters have no production deadline. A passing normal-path test does not establish exception safety for root.

### Unchanged isolated I candidate

I uses a separate accepted-income counter, snapshot amount, pending-write descriptor and expected revision. It compares canonical gameplay records while checking nested Writer separately. Protected queue cleanup releases ownership on handled exceptions. Reconcile applies an exact matching revision once, keeps later income pending and prevents a blind write over unresolved outcomes. Structured receipts carry Id, Fingerprint, Revision and Result, with replay before transformation.

These isolated accounting behaviors remain intact in its 50-case regression and most new scenarios. Two new acceptance cases expose limits.

1. **Shutdown versus acquisition.** Load checks global closing only before Acquire yields. Shutdown enumerates loaded profiles, omits the pending acquisition and returns success. Releasing the acquisition barrier then installs a new writable profile. Candidate P10 and J05 fail. Root additionally accepts a Load started after shutdown in P09.
2. **Accepted uncheckpointed income.** AddIncome(13) returns true, then an administratively interrupted session hands ownership to a fresh service sharing the same store. Reload returns 100 instead of 113. Candidate and root P24 fail. Income exists only in memory until a confirmed checkpoint. The assignment's no-lost-acknowledged-income requirement has not been met or redefined.

### Lifecycle and recovery gaps

- PlayerRemoving ignores Close's result. BindToClose ignores Shutdown's result. Neither caller owns a bounded retry or recovery notification.
- Failed closing profiles and clean profiles with pending ambiguous writes are skipped by the ordinary dirty/non-closing checkpoint sweep.
- Candidate Shutdown is sequential and has no global drain budget or accounting for pending/failed acquisitions. A timed-out waiter does not safely cancel a backend write.
- CollectionService checks player presence before Load, then allocates a plot after yielding Load without a second departure fence.
- Per-Player queue maps do not serialize distinct Player objects with the same UserId across services. Adapter ownership must provide that guarantee.
- Accepted earnings, pending descriptors and mock receipts disappear on process loss. Checkpoint intervals do not prove a hard crash-loss bound during outages.
- The nominal one-second income loop does not settle measured elapsed time. Rate changes, unknown placement outcomes and long scheduling delays remain outside the accounting proof.
- Generic operation replay is unsupported by root. Candidate's structured receipt API still conflicts with current legacy string receipt callers, optional IDs and newly generated IDs on each hatch click.

## 4. Deterministic harness and results

The [new harness README](../tests/persistence-acceptance/README.md) gives exact build, start and paginated polling commands. It extends existing I infrastructure, with no new framework. StoreRegistry creates an independent barrier store for each case. SessionFixture clones service modules to simulate sessions sharing that one case's store. All generated compositions select Mock and use an inert DataStore constructor sentinel.

Entry and release are separate latched predicates. Tests wait for a specific planned operation to enter before adding income or starting lifecycle work. Worker/cleanup guards are 3 seconds, adapter entry guards 2 seconds and case guards 8 seconds. Timeout guards bound failures and never establish event order. Diagnostics capture live session data, stored records, calls and outcomes before teardown. All final tests completed with zero unexpected timeouts.

The explicit administrative handoff clears a test lease and its expiry field. It does not simulate distributed expiry timing or a real server process restart. A fresh store case demonstrates volatility, without making a durable claim. No Roblox client RemoteFunction is used by persistence tests.

| Suite | Run 1 | Fresh-Play run 2 | Unexpected timeouts per run |
| --- | --- | --- | --- |
| I accounting/recovery regression | 50/50 pass | 50/50 pass | 0 |
| New persistence acceptance, I candidate | 23/25 pass | 23/25 pass | 0 |
| New persistence acceptance, root | 13/25 pass | 13/25 pass | 0 |
| J adapter/readiness regression | 1/8 pass | 1/8 pass | 0 |
| Total | 87/108 pass, 21 fail | 87/108 pass, 21 fail | 0 |

There are 108 distinct final cases and 216 executions. This total excludes visual checks and two harness-development runs. Each repeat has separately captured diagnostic data and identical case outcomes.

The I 50 include the 21 scenarios as mapped to I's documented recovery contract, 29 targeted cases, deliberate harness diagnostics and a production-defect negative control. They do not mean historical H or production achieved 50 successful business transactions. P25's passing outcome explicitly demonstrates a new volatile store resets data.

Evidence is retained for [I run 1](evidence/assignment0063-regression-run1.json), [I run 2](evidence/assignment0063-regression-run2.json), [acceptance run 1](evidence/assignment0063-persistence-run1.json), [acceptance run 2](evidence/assignment0063-persistence-run2.json), [J run 1](evidence/assignment0063-readiness-run1.json) and [J run 2](evidence/assignment0063-readiness-run2.json). Full messages, notes and state diagnostics accompany every result. Synthetic lease GUIDs were consistently aliased to test-lease-NNNN for tracked evidence. Raw captures and the identity-preserving alias map remain in ignored assignment scratch. No secret-scan exception was broadened.

### Harness bring-up corrections

The [initial require-error run](evidence/assignment0063-persistence-initial-harness-error.json) failed before testing either subject. StoreRegistry returned assert(value, message), which propagates multiple return values and violates ModuleScript's single-result requirement. Assigning the asserted adapter locally and returning it fixed this test-only bug.

The [pre-fixture-correction run](evidence/assignment0063-persistence-before-fixture-correction.json) exposed root's dirty debit-refund state causing an unplanned Close write in P14. An optional planned close-if-dirty write lets that fixture reach its intended receipt-replay assertion. Final P14 still fails on root with UnexpectedReplay. No expected accounting or replay result was weakened. Both development runs are excluded from final totals.

After final executions, the builder's manifest enumeration was improved to traverse every actual mapped Rojo input. A new composition built successfully and its Lua input hashes match the tested composition. The runtime tests were not rerun for this manifest-only tooling change. The [tested acceptance manifest](evidence/assignment0063-persistence-manifest.json) retains all 18 source/tooling hashes from execution, including the earlier builder hash. Verification identifies the expected later builder difference explicitly. The [readiness manifest](evidence/assignment0063-readiness-manifest.json) records J inputs.

## 5. Adapter compatibility and durability

J reproduced its historical results twice. J01 passes using the actual unchanged production Mock with candidate debit and Flush. The fixture's optional private diagnostic getter reports a nil-method error for this mock, whose private records have no inspection API. J01 asserts public results and revision. That diagnostic limitation is retained in evidence.

| Component | Assessment and remaining risk |
| --- | --- |
| MockPersistence | Volatile. Normal candidate debit/Flush works. Update still accepts the old writer after Release because Release leaves Writer with expiry zero and Update does not check expiry. The barrier double rejects that writer. J07 fails |
| DataStoreAdapter envelope | Acquire uses nested Writer, while Update writes root LeaseToken/Generation/LeaseExpiresAt and removes Writer. Candidate cannot accept its successful commit. J02 returns Conflict with live revision/coins 0/100 and stored 1/0 |
| Ambiguous Release | Side effect removes Writer. A retry cannot verify the same completed session and returns Conflict. J03 retains closing state |
| Generation fencing | Each fresh service starts generation 1, while adapter checks stored generation against it even after release. J04 cannot acquire the released record |
| Metadata and user IDs | Callbacks omit existing metadata and associations. FakeStore models documented clearing of omitted returns. J08 fails preservation |
| Receipt compatibility | Legacy strings lack structured fingerprint/revision data. J06 fails candidate replay. A 64-entry append ceiling rejects new structured transactions and has no eviction policy. It preserves existing proof by refusing capacity, while naive pruning would permit old generic replays |
| Real UpdateAsync | Callback replay, serialization, caching, throttling, budgets and distributed ambiguity were not exercised. FakeStore supplies cloned values, nil cancellation and a write-then-error fault only |
| Startup and leases | PrepareMockProfile remains Mock-only. No real lease heartbeat, expiry/takeover, cross-process generation allocator or production DataStore startup has passed |

The J builder replaces exactly one copied adapter initializer with FakeStore. Original Acquire/Update/Release callback bodies remain unchanged. Connect returns before acquiring DataStoreService. No production backend was activated or contacted. Current official [DataStore guidance](https://create.roblox.com/docs/cloud-services/data-stores) was read in full. Its UpdateAsync callback requirements, metadata handling and shutdown limitations remain validation obligations. The current [Animator LoadAnimation reference](https://create.roblox.com/docs/reference/engine/classes/Animator#LoadAnimation) was also consulted. Roblox unit-test and documentation skills guided the harness work.

## 6. Economy recovery and main loop gate

The [007.1 reconciliation](ASSIGNMENT_007_1_ECONOMY_RECONCILIATION.md) still describes the preserved scene states. Saved Economy retains the older accounting proposal, old instrumented mock and approved presentation. Newer auto-recovery retains root versions of the five previously differing scripts. Both are preserved. Neither includes I. Saved FULLMAP contains the older proposal and test controls. Root now shares only the three approved presentation modules. Its persistence remains the original root version.

No canonical economy implementation was selected. No bulk sync was used to make the files agree. The older saved proposal, original root and I candidate retain separate known limitations. A timestamp or working visual loop cannot resolve transaction safety.

| Main loop transition | Current evidence | Readiness |
| --- | --- | --- |
| Join and initialize | Ready, 100 coins, revision 0 in saved FULLMAP copy | PASS for this local single-client check |
| Allocate home plot | Plot_01 and matching AssignedUserId | PASS for this local single-client check |
| Obtain Egg | Starter flag, correct existing preview and successful asset fetch | PASS for existing HUD flow |
| Interact and hatch | Client-to-server request succeeds, debit 100, one bound creature | PASS for diagnostic request. Physical button/touch untested |
| Present Tucklet | Approved template, texture, five bones and expected scale | PASS for captured static desktop display |
| Ownership | One bound NM001, slot/ID agree | PASS in tested session. Cross-user acceptance untested |
| Pedestal | Placement succeeds, zero marker gap, no collision | PASS on Plot_01 slot 1. Other plots/slots untested |
| Earn Dream Coins | Rate 1, balance and HUD increase | PASS locally. Crash conservation BLOCKED |
| Collection and UI | Bound row, placed status, hidden Egg row and disabled removal agree | PASS in captured desktop session |
| Runtime idle | Source action exists, no usable Studio animation reference or tracks | BLOCKED |
| Leave/rejoin in same backend | Deterministic simulated Close/Load scenarios tested | Partial component coverage. Real reconnect untested |
| New server/fresh Play | Resets to 100 and empty collection with Mock | BLOCKED for durability |
| Integration/release | Candidate acceptance 23/25 and J 1/8 | BLOCKED |

No actual root-persistence/FULLMAP integration, multi-client security, reconnect transport, touch acceptance, mobile layout or performance acceptance is claimed. No screenshot from the owner-open main or old QA scene was used as a substitute for the disposable-copy check.

## 7. Recommended next assignment and rollback

Continue with one isolated persistence compatibility/recovery assignment before any integration.

1. Define an explicit durable income-acknowledgement/crash contract that satisfies the requested conservation requirement. Keep P24 failing until the implementation or an explicitly approved requirement resolves it. A memory-only mock cannot prove backend durability.
2. Fence every acquisition completion against shutdown/departure, drain in-flight and failed acquisitions, and handle release outcomes with bounded lifecycle ownership. Add same-UserId/different-Player cases and failed-close retry ownership.
3. Standardize adapter Writer envelopes, atomic generation fencing, released/expired-token behavior, idempotent release verification and metadata/user-ID preservation in disposable copies.
4. Design legacy receipt decoding, one receipt owner, stable retry intent, canonical server fingerprints and retention/capacity behavior. Preserve existing receipt proof. Test later revisions, serialized results, pruning boundaries and rollback readers.
5. Re-run I50, P50 and J8 in fresh compositions at least twice. Extend fake UpdateAsync callback-retry/serialization coverage. Then exercise actual callers and multi-client lifecycle in a disposable FULLMAP copy, using an explicitly selected candidate.
6. Resolve an existing approved Tucklet idle reference and verify tracks and deformation. Any new asset upload or isolated cloud persistence test needs its own explicit authorization. This assignment grants neither.

Potential later production migration remains the exact service/adapter/caller/config plan in J, subject to the new P10/P24 findings. Current work does not authorize that migration. The first integration gate requires all applicable target contracts to pass and the backend limitations to be explicitly accepted.

Rollback of this assignment's presentation requires a new reviewed Git commit restoring the three prior script versions, plus a source build and disposable visual check. Restore their exact pre-change hashes from the baseline inventory. Do not revert player records, overwrite scenes, replace backups, rewrite Git history or force-push. Keep all persistence test evidence and failed cases when reverting a presentation change.

## 8. Integrity, build and checkpoint verification

The [final hash comparison](evidence/assignment0063-verification.json) compares every original tracked file against the initial 381-file inventory. Intended pre-existing modifications are README, decision log and the three presentation scripts. The separate QA hash difference is preserved and explicitly excluded from this assignment's checkpoint. All other original tracked inputs match, including approved assets, persistence code/configuration, isolated I/H/J subjects/tests and both economy backups.

| Protected input | SHA-256 verified against current assignment baseline |
| --- | --- |
| FULLMAP | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| Saved Economy backup | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| Auto-recovery backup | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |
| Root ProfileService | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| Isolated I ProfileService | `C66E95CA122ABD123C9C676B587EDE1362C8465DA4792EE9BFE92FAE72DEBF26` |
| Original historical I temporary harness | `03D8622B02A8EA3189AB3969D12F3F09B50AB5EF5DD924992CB585096F3D44F9` |

The complete snapshot and asset comparison is in the verification JSON. These are current-assignment baseline values. Earlier reports may record different historical scene states.

Root Rojo build and the revised harness builder passed. Result JSON consistency, local documentation links, whitespace, scoped staging and secret scanning are checked before the authorized ordinary main commit/push. The checkpoint includes only this assignment's source, tests, report and evidence. The QA binary and separate visual-audit document remain local unrelated work. No scratch, generated place, approved asset binary or protected scene is staged. The existing ignored scratch/assignment0071 folder is retained.

The task ends with a documented BLOCKED readiness decision. Neither a GitHub checkpoint nor a passing presentation check establishes completed accounting repair, durable persistence or FULLMAP economy integration.

## 9. Complete final case results

The following tables are generated from the two saved final results for each suite. PASS and FAIL report the asserted test contracts, including explicitly labeled negative controls and boundary diagnostics.

### I accounting/recovery regression, 50 cases

| Case | Group | Run 1 | Run 2 |
| --- | --- | --- | --- |
| Harness cancels a stalled yielding worker | Original21 | PASS | PASS |
| Harness release before entry is latched | Original21 | PASS | PASS |
| Harness missing release has a named deadline | Original21 | PASS | PASS |
| Control reproduces production debit refund | Original21 | PASS | PASS |
| Commit successful 100 coin debit | Original21 | PASS | PASS |
| Commit preserves income during yielding debit | Original21 | PASS | PASS |
| Flush succeeds and repeated clean Flush is a no op | Original21 | PASS | PASS |
| Flush success preserves income after snapshot | Original21 | PASS | PASS |
| Flush definite failure retains its snapshot income | Original21 | PASS | PASS |
| Flush failure preserves income during write and retry succeeds | Original21 | PASS | PASS |
| Commit failure permits subsequent successful debit | Original21 | PASS | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | Original21 | PASS | PASS |
| Commit ambiguous non write retries once | Original21 | PASS | PASS |
| Flush ambiguous result preserves concurrent income | Original21 | PASS | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | Original21 | PASS | PASS |
| Commit ambiguous result after prior success reconciles | Original21 | PASS | PASS |
| Flush ambiguous result after prior success reconciles | Original21 | PASS | PASS |
| Queue drains after a normally released adapter barrier | Original21 | PASS | PASS |
| Entry barrier acknowledges readiness independently of release | Original21 | PASS | PASS |
| Reset rejects an active write and preserves queued Flush | Original21 | PASS | PASS |
| Queue recovers after an adapter exception | Original21 | PASS | PASS |
| Acquire exception retries safely | Targeted | PASS | PASS |
| Acquire exhausted exceptions permit a later Load | Targeted | PASS | PASS |
| Acquire exception after lease acquisition reuses the session | Targeted | PASS | PASS |
| Update exception before side effect permits successful retry | Targeted | PASS | PASS |
| Update exception after commit applies exactly once | Targeted | PASS | PASS |
| Reconciliation acquire exception retains outcome and income | Targeted | PASS | PASS |
| Release exception permits idempotent Close retry | Targeted | PASS | PASS |
| Release exception after side effect is safely repeatable | Targeted | PASS | PASS |
| Close retry after failed final Flush retains earnings | Targeted | PASS | PASS |
| Transform exception discards partial changes and releases queue | Targeted | PASS | PASS |
| Rejected mutation leaves no partial receipt or debit | Targeted | PASS | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | Targeted | PASS | PASS |
| Receipt replay after later revision does not debit or grant twice | Targeted | PASS | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | Targeted | PASS | PASS |
| Committed receipt cannot be mutated by a later transaction | Targeted | PASS | PASS |
| Concurrent replayed transaction shares one committed receipt | Targeted | PASS | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | Targeted | PASS | PASS |
| Failed Flush last retry preserves all income for next mutation | Targeted | PASS | PASS |
| Successive ambiguous revisions conserve concurrent income | Targeted | PASS | PASS |
| Failed transaction has no partial receipt and later retry succeeds | Targeted | PASS | PASS |
| Reset after Close fences stale barrier handles | Targeted | PASS | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | Targeted | PASS | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | Targeted | PASS | PASS |
| Reentrant mutation rejects safely without queue corruption | Targeted | PASS | PASS |
| Income during transaction staging remains pending after commit | Targeted | PASS | PASS |
| Receipt replay survives Close and Load in the mock session | Targeted | PASS | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | Targeted | PASS | PASS |
| Receipt capacity rejects a new operation while replay remains valid | Targeted | PASS | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | Targeted | PASS | PASS |

### New persistence acceptance, 25 scenarios per subject

Each result cell gives run 1 / run 2. Root receipt failures expose the absent structured-operation contract. P25 is the explicit volatility diagnostic.

| Scenario | I candidate | Root |
| --- | --- | --- |
| P01 new profile | PASS / PASS | PASS / PASS |
| P02 existing profile | PASS / PASS | PASS / PASS |
| P03 successful save and reload | PASS / PASS | PASS / PASS |
| P04 failed save retains income | PASS / PASS | FAIL / FAIL |
| P05 retry after failed save and reload | PASS / PASS | FAIL / FAIL |
| P06 player departure saves before reload | PASS / PASS | PASS / PASS |
| P07 departure failure then successful retry | PASS / PASS | PASS / PASS |
| P08 shutdown saves loaded profiles | PASS / PASS | PASS / PASS |
| P09 shutdown rejects later Load | PASS / PASS | FAIL / FAIL |
| P10 shutdown fences pending Load | FAIL / FAIL | FAIL / FAIL |
| P11 departure during held transaction | PASS / PASS | FAIL / FAIL |
| P12 interrupted committed transaction reloads | PASS / PASS | PASS / PASS |
| P13 interrupted uncommitted transaction reloads | PASS / PASS | PASS / PASS |
| P14 duplicate receipt after reload | PASS / PASS | FAIL / FAIL |
| P15 receipt after later revision and reload | PASS / PASS | FAIL / FAIL |
| P16 receipt fingerprint mismatch | PASS / PASS | FAIL / FAIL |
| P17 conflicting revision fences stale write | PASS / PASS | PASS / PASS |
| P18 concurrent players remain independent | PASS / PASS | FAIL / FAIL |
| P19 active session ownership conflict | PASS / PASS | PASS / PASS |
| P20 stale writer after explicit handoff | PASS / PASS | PASS / PASS |
| P21 failed Flush with concurrent income | PASS / PASS | FAIL / FAIL |
| P22 repeated Flush and income are conserved | PASS / PASS | PASS / PASS |
| P23 successful 100 coin debit | PASS / PASS | FAIL / FAIL |
| P24 acknowledged income survives interruption | FAIL / FAIL | FAIL / FAIL |
| P25 boundary fresh mock has no durability | PASS / PASS | PASS / PASS |

### Exact new acceptance failures

| Subject and case | First assertion message | Captured notes |
| --- | --- | --- |
| Candidate P10 shutdown fences pending Load | ServerStorage.UnitTest.RunUnitTest:29: expected falsy | Load completed after Shutdown=true |
| Candidate P24 acknowledged income survives interruption | ServerStorage.UnitTest.RunUnitTest:26: expected 113, got 100 | acceptedIncome=13 reloaded=100 expected=113 |
| Root P04 failed save retains income | ServerStorage.UnitTest.RunUnitTest:26: expected 113, got 100 | live=100 stored=100 |
| Root P05 retry after failed save and reload | ServerStorage.UnitTest.RunUnitTest:26: expected 113, got 100 |  |
| Root P09 shutdown rejects later Load | ServerStorage.UnitTest.RunUnitTest:29: expected falsy |  |
| Root P10 shutdown fences pending Load | ServerStorage.UnitTest.RunUnitTest:29: expected falsy | Load completed after Shutdown=true |
| Root P11 departure during held transaction | ServerStorage.UnitTest.RunUnitTest:26: expected 97, got 107 |  |
| Root P14 duplicate receipt after reload | ServerStorage.UnitTest.Cases.Persistence_Test:6: UnexpectedReplay |  |
| Root P15 receipt after later revision and reload | ServerStorage.UnitTest.Cases.Persistence_Test:6: UnexpectedReplay |  |
| Root P16 receipt fingerprint mismatch | ServerStorage.UnitTest.RunUnitTest:26: expected ReceiptConflict, got UnexpectedTransform |  |
| Root P18 concurrent players remain independent | ServerStorage.UnitTest.RunUnitTest:26: expected 90, got 100 |  |
| Root P21 failed Flush with concurrent income | ServerStorage.UnitTest.RunUnitTest:26: expected 113, got 100 |  |
| Root P23 successful 100 coin debit | ServerStorage.UnitTest.RunUnitTest:26: expected 0, got 100 | live=100 stored=0 |
| Root P24 acknowledged income survives interruption | ServerStorage.UnitTest.RunUnitTest:26: expected 113, got 100 | acceptedIncome=13 reloaded=100 expected=113 |

### J adapter/readiness regression, eight cases

| Case | Run 1 | Run 2 | Captured notes |
| --- | --- | --- | --- |
| J01 production Mock supports candidate debit and Flush | PASS | PASS | real Mock debit and Flush returned success at revision 2 |
| J02 candidate accepts DataStoreAdapter committed gameplay record | FAIL | FAIL | returned=false error=Conflict liveRevision=0 storedRevision=1 liveCoins=100 storedCoins=0 |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | FAIL | FAIL | first=false/Unknown retry=false/Conflict retained=true |
| J04 released DataStore record permits a fresh server generation | FAIL | FAIL | fresh-server acquisition=Conflict |
| J05 Shutdown prevents an in flight Load from becoming writable | FAIL | FAIL | shutdown=true loaded=true loadError=nil writable=true |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL | legacy replay=false/ReceiptConflict transformInvoked=false |
| J07 production Mock rejects Update after Release | FAIL | FAIL | post-release Update=Committed |
| J08 DataStoreAdapter preserves existing user IDs and metadata | FAIL | FAIL | Acquire=Committed retainedUserIds=0 retainedMetadata=nil |
