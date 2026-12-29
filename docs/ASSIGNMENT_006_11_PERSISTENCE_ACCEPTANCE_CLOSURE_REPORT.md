# Assignment 006.11 — Persistence Acceptance Closure and Readiness Audit

## Final local verification and current readiness

**Local repair acceptance PASS. DataStore readiness BLOCKED.** The historical audit below records the failures before the subsequent verified corrections. Those local transaction, adapter, income-owner and shutdown defects have now passed their explicit acceptance contracts. The [local persistence repair report](ASSIGNMENT_006_12_PERSISTENCE_REPAIR_REPORT.md) records the exact source changes, reproduction procedure, retained failures and limitations.

The final suite passed 217/217 case executions twice in fresh Play, with zero unexpected runner timeouts. An exported ambiguous purchase also recovered in a newly launched Studio process, with one creature, no repeated transform and a subsequent successful income checkpoint. Both offline gameplay sessions passed hatch, placement, receipt replay, acknowledged income and checkpointing. All 28 existing Tucklet animation runtime checks passed twice, with three observed wraps, one track and zero pivot drift in both client observations.

The changes add exception-safe queue cleanup, full pending-write reconciliation, immutable receipts, a same-key income journal, bounded income scheduling and gameplay lifecycle ownership. Mock remains selected. No live Roblox persistence, asset upload or publication occurred. FULLMAP, protected snapshots, approved assets, animation integration and concurrent work remain preserved by SHA-256 verification.

The next persistence recommendation for Assignment 006.12 is now narrowed to explicit approval and execution of the disposable-universe backend plan. Real backend retries, budgets, multi-writer takeover, crash/reconnect durability and multi-client acceptance remain open. Multiplayer stealing and cross-profile ownership transfers require separate implementation approval. Local acceptance does not close those gates.

## Initial audit verdict

**BLOCKED.** Tested on 2026-12-29. The active gameplay persistence implementation still has reproducible transaction-recovery, receipt, shutdown and adapter failures. Acknowledged income is volatile until a successful save. The latest isolated candidate passes its explicit local contracts, but its integration and Roblox backend behavior remain unaccepted.

This assignment implements narrowly verified root accounting and transform corrections. Persistence acceptance and the accounting repair remain incomplete. Assignment 007 stealing and ownership-transfer implementation should wait for Assignment 006.12 closure.

At this initial audit stage, no commit or push was made because required acceptance gates remained failing. The existing Git checkpoint remains `ad42c30cf87aeedf6b677e08f3b099b6162b0834`. No DataStore was accessed, no assets were uploaded and no experience was published.

## Starting state and previous acceptance

The read-only audit confirmed branch `main`, local HEAD and advertised `origin/main` at `ad42c30cf87aeedf6b677e08f3b099b6162b0834`. The remote is `https://github.com/TsmHabib03/STEAL-A-NIGHTMARE.git`.

Existing concurrent work was hashed before changes and preserved.

- Modified `Assignment006_2/Dreamyard-006_2-QA.rbxl`.
- Untracked visual audit, visual enhancement design and `docs/evidence/assignment007/`, totaling 16 untracked files.

The audit read README, decision log, roadmap, prototype specification and persistence architecture, then reviewed assignments 006.1R through 006.6 and the 006.10 acceptance record. Relevant historical findings were checked against current source and fresh execution.

| Previous record | Accepted boundary |
| --- | --- |
| 006.1R-H | Deterministic synchronization investigation, 19/21 with two ambiguous-result failures |
| 006.1R-I | Isolated recovery implementation, 50/50 twice |
| 006.1R-J | Production integration readiness BLOCKED |
| 006.3 and 006.4 | Additional mock, adapter and receipt findings with isolated corrections |
| 006.5 | Journal, shutdown and migration closure on an unpromoted subject |
| 006.6 | Local scheduling and adapter contracts pass, production/DataStore readiness BLOCKED |
| 006.10 | Approved automatic local Tucklet animation integration, 28/28 in two fresh sessions. No persistence-readiness certification |

The active Rojo paths still resolve to `src/server/ProfileService.lua`, `MockPersistence.lua` and `DataStoreAdapter.lua`. `StorageConfig.Adapter` remains `Mock`. The Readiness0066 implementation under `Assignment006-Isolated/Readiness0066/src/server/` is separate and unpromoted.

### Important runtime-source finding

A read-only inspection of the existing `Tucklet-0068-Disposable.rbxl` Studio instance found that its embedded `ServerScriptService.NightmareServer.ProfileService` matches `Assignment006-Isolated/src/server/ProfileService.lua` after newline normalization. It differs from the Git root ProfileService at `ad42c30`.

The embedded UTF-8 source SHA-256 is `DE6D61FA3A9AE5FC25FB4C5B6B8C0488960BDEFE3EA477B79DBEBA967E333076`. That older isolated proposal already changes the debit calculation. This explains why the 006.10 animation smoke test could report a zero balance after the 100-coin hatch while the Git gameplay source still refunded that debit.

The 006.10 presentation approval remains unchanged. Its persistence smoke result cannot certify the Git root implementation. The Studio source and visual QA copy were left untouched. See [embedded comparison](evidence/assignment00611/embedded-comparison.json).

## Reproduction and harness architecture

The [test README](../tests/persistence-audit/README.md) contains the full procedure and group mapping.

1. Build `tests/persistence-audit/BuildHarness.ps1` into a new scratch directory.
2. Open its local `Harness.rbxl`. Confirm zero GameId and PlaceId, Mock configuration and disabled automatic runner.
3. Start fresh Play and invoke `RunUnitTest.start(nil, group)` from server Command Bar.
4. Poll separately until Complete, then read all five-case result pages.
5. Stop Play before the next group. Execute every group twice in separate fresh Play sessions.

The builder composes historical harnesses without editing them. It pins the actual root subjects separately from historical I, the 006.4 subject and Readiness0066. It records every resolved input SHA-256 before Rojo compilation. The original root baseline was recovered from `ad42c30` into scratch and verified against the initial working-tree hash before the additional recovery probes ran.

Fresh module clones isolate profiles, queues and background schedulers. Explicit operation-scoped barriers hold transforms and adapter calls at known entry points. Tests release those barriers directly. There are no arbitrary synchronization delays and no client RemoteFunctions in the persistence tests. Existing retry backoff remains part of the subject behavior.

Each case has an eight-second execution bound and three-second cleanup bound. Capture automation adds a ten-minute group deadline. Queue probes deliberately bound a subsequent operation at 0.2 seconds. Their `operation timeout` failure demonstrates a stuck queue and remains an acceptance failure. The unexpected runner-timeout count is zero.

The native-shaped tests inject FakeStore into a generated copy of the actual root DataStoreAdapter through one checked store-initialization seam. Connect sees that existing store and never obtains a Roblox DataStore. Production adapter files remain unchanged. All test controls live under `tests/` or generated `scratch/` paths.

Two evidence transport problems were corrected during investigation. Long shell arguments exceeded Windows process limits, and unchecked asynchronous file writes omitted some early captures. The accepted evidence was recaptured with checked chunked UTF-8 writes. The evidence validator checks every summary, page, case count, repeated-run result and expected change. Studio numeric-object arrays are normalized explicitly. Synthetic lease UUIDs are aliased for the retained evidence, with raw responses and the alias map kept locally.

## Fresh before-and-after results

All 12 groups ran twice before and twice after the correction. Each run contains 295 case outcomes. The 48 complete captures contain **1,180 case executions**.

| Suite and subject | Before run 1 | Before run 2 | After run 1 | After run 2 |
| --- | --- | --- | --- | --- |
| Recovery, Readiness0066 and root refund control | 50/50 | 50/50 | 49/50 | 49/50 |
| Original persistence controls, historical I and root | 36/50 | 36/50 | 42/50 | 42/50 |
| Historical 006.4 persistence subject | 24/25 | 24/25 | 24/25 | 24/25 |
| Historical adapter/migration review | 7/8 | 7/8 | 7/8 | 7/8 |
| Existing reliability regressions | 25/25 | 25/25 | 25/25 | 25/25 |
| Existing closure regressions | 35/35 | 35/35 | 35/35 | 35/35 |
| Explicit latest persistence contract | 25/25 | 25/25 | 25/25 | 25/25 |
| Explicit latest receipt/adapter contract | 8/8 | 8/8 | 8/8 | 8/8 |
| Latest scheduler, budget and native-shaped adapter contracts | 33/33 | 33/33 | 33/33 | 33/33 |
| New root accounting cases | 2/16 | 2/16 | 16/16 | 16/16 |
| Root adapter review | 1/8 | 1/8 | 2/8 | 2/8 |
| New recovery probes, six root and six Readiness0066 | 6/12 | 6/12 | 8/12 | 8/12 |
| Total per run | 252/295 | 252/295 | 274/295 | 274/295 |
| Unexpected runner timeouts | 0 | 0 | 0 | 0 |

The recovery suite's single new failure is its unchanged negative control, `Control reproduces production debit refund`. It expects the old incorrect live balance of 100 after debiting 100. The corrected root returns 0. The control is retained and recorded FAIL. No count has been relabeled. All previously passing functional assertions remain passing.

The original root persistence subset improves from 13/25 to 19/25. P04, P05, P11, P18, P21 and P23 now pass. Historical I remains 23/25. Its P10 and P24 failures remain visible.

The historical 006.4 P10 failure and historical review J06 failure also remain visible. The explicit latest contracts distinguish a pending shutdown from completed shutdown and require evidence before migrating a legacy receipt. Their passing results do not erase the older assertions or establish root compatibility.

Every case and outcome is listed in [CASE_RESULTS.md](evidence/assignment00611/CASE_RESULTS.md). All per-case diagnostics are retained in adjacent baseline and final JSON captures. [summary.json](evidence/assignment00611/summary.json) records the exact transitions.

### New recovery probes

| Probe | Root before | Root after | Readiness0066 before and after |
| --- | --- | --- | --- |
| B01 transform exception followed by a save | FAIL | PASS | PASS |
| B02 adapter throws after committing a debit | FAIL | FAIL | PASS |
| B03 acquisition response throws after obtaining ownership | FAIL | FAIL | PASS |
| B04 unresolved clean ambiguous transaction followed by Flush | FAIL | FAIL | PASS |
| B05 transform attempts an invalid negative balance | FAIL | PASS | PASS |
| B06 second write through the native-shaped adapter after a debit | FAIL | FAIL | PASS |

## Root causes and implemented corrections

Only `src/server/ProfileService.lua` changed in production source. The two adapters, StorageConfig, gameplay callers and animation integration remain unchanged. The correction uses the existing income counter and queue architecture. It introduces no production test switches or new persistence subsystem.

### Debit and yielding commit accounting

The previous success calculation used the difference between the old live balance and the proposed balance as income. A legitimate debit of 100 therefore looked like 100 earned during the write and was added back.

Mutate now snapshots `IncomeSinceCheckpoint` before cloning and invoking the transform. Success installs the committed record and adds only the counter delta earned after that snapshot. Taking the watermark before the transform also covers a transform that yields. The same application helper handles a fully verified ambiguous success after prior revisions.

Successful adapter results also copied Writer metadata into the live profile. Subsequent proposals retained that field. Unknown-result comparison removed Writer from the actual record while retaining it in the wanted payload, so a later otherwise matching write failed reconciliation. The correction removes Writer from the installed live profile and normalizes the wanted payload before comparison. LastPersistedCoins and checkpoint time continue to update through the shared success helper. This fixes the tested immediately resolvable ambiguity after previous revisions. It does not implement retained recovery for an unavailable reconciliation response.

A01–A03 and A11–A13 pass with matching live and stored balances and exact revisions.

### Failed and repeated Flush

The previous failed Flush subtracted the entire income counter, cleared Dirty and reset the counter. This discarded pre-snapshot earnings and income received while the write yielded.

Failure now preserves the live balance, Dirty flag and income watermark. Success consumes the watermark represented in the committed snapshot and retains newer income as dirty. A queued Flush rechecks Dirty after acquiring queue ownership, so a preceding successful write can make it a clean no-op without advancing the revision.

A04–A09 and A14 pass. The tests cover failed writes with concurrent income, successful writes with concurrent income, repeated Flush, queued Flush and a successful later mutation.

### Transform exceptions and invalid staged profiles

A transform exception previously escaped before queue release. Mutate now protects the transform call, discards its staged clone on error, releases ownership and returns InternalError. A transform has not yet submitted adapter work, so this cleanup has a known transaction outcome.

The staged profile is validated before Update. A negative balance returns InvalidMutation and never reaches storage. AddIncome rejects nonpositive, fractional, nonfinite and unsafe-overflow amounts before modifying live state. This preserves the existing positive-integer currency model.

B01, B05, A10 and A15 pass after correction. A16 retains the existing valid legacy hatch-receipt representation and normal integer income. Full adapter exception safety remains unresolved.

## Outstanding failures and remaining risks

The inventory below distinguishes reproducible defects, source-confirmed architectural gaps and unexecuted platform validation. Related tests can expose the same underlying issue.

| Issue | Reproduction or evidence | Current impact and required next work |
| --- | --- | --- |
| Adapter exception can poison a mutation queue | B02 commits through a wrapper, then throws. A subsequent save exceeds its explicit 0.2-second bound | Root has no protected outcome-aware boundary around Update, reconciliation or Close. Blind cleanup would leave an unknown committed result. Retain transaction identity and resolve it before further writes |
| Acquisition retry loses ownership identity | B03 commits Acquire, then throws and repeats Load. The new token/generation conflicts | Retain the original acquisition attempt until ownership is resolved. Handle invalid acquired records and cleanup without abandoning a lease |
| Unresolved ambiguity is forgotten | B04 commits an Unknown debit and makes reconciliation unavailable. The live profile remains at 100 while storage is 0. Clean Flush reports success | Persist an in-memory pending transaction descriptor, fence new mutations, reconcile before success and expose a pending state |
| Native adapter changes its ownership envelope between writes | B06 first Update writes legacy LeaseToken/Generation fields and removes Writer. Its next Update requires Writer and returns Conflict | Choose one compatible ownership representation and migrate old fields atomically. The current root adapter is unsafe to select |
| Native Release is not idempotent | Root J03 retries a release after an ambiguous success and receives Conflict | Recognize already-released ownership without releasing another writer |
| Cross-server generation comparisons reject valid takeover | Root J04 releases, then acquires with a fresh server generation and receives Conflict | Treat local generation separately from durable lease fencing |
| Native callback drops user IDs and metadata | Root J08 observes absent callback return values | Preserve UpdateAsync's full value, user IDs and metadata contract on every relevant branch |
| Production Mock permits writes after Release | Root J07 receives Committed after ownership should have ended | Bring Mock ownership and expiry behavior into agreement with the chosen adapter contract |
| Shutdown admits late and in-flight Load | Root P09, P10 and J05 publish a writable profile after shutdown starts | Fence admission before and after yielding Acquire. Track pending loads and a completed-versus-pending shutdown result |
| Generic receipt replay and fingerprints are absent | Root P14–P16 and J06. The root two-argument Mutate API ignores the proposed operation descriptor | Define a caller-compatible operation envelope and validate duplicate IDs, fingerprints, results and exact revision behavior |
| Income acknowledgment is volatile | Root P24 and historical I P24 reset the service after AddIncome acknowledges 13. Reopened state is 100 rather than 113 | Define durable acknowledgment or an explicitly pending API and integrate it into gameplay. The latest journal candidate's stronger acknowledgment contract has local tests only |
| Gameplay has not adopted the latest persistence lifecycle | Source inspection of CollectionService, NightmareServer and client calls | Current income loop adds a nominal rate per iteration, ignores the boolean outcome, and has no journal-aware pending projection. Player removal and BindToClose ignore recovery results. Coordinate caller, scheduler and lifecycle changes |
| Record validation remains incomplete | Root source inspection | Revision range, safe serialized schema, committed adapter payload validation, read-only profile access and ownership envelopes need stronger contracts. The new precommit validation closes only the reproduced invalid staged-profile defect |
| Queue and backend liveness are unbounded in root | Source inspection and B02 | Queue waiting and adapter yields have no root deadline. Reentrant or nonreturning trusted transforms remain a risk. The harness cancels test workers, which is not evidence that production can cancel an arbitrary backend call |
| Receipt lifecycle has availability and migration limits | Current caller and latest isolated receipt implementation | The 64-entry cap rejects excess entries and has no eviction. No duplicate caused by eviction was observed because entries are retained. Generic lifetime capacity and safe retention remain unresolved. Legacy strings need proven hatch state before migration |
| Latest candidate still has unvalidated assumptions | Readiness0066 source and prior J/006.6 boundaries | Same-revision payload immutability, mixed-version writers, all malformed-record paths, real budgets, lease renewal under outages and journal growth need explicit acceptance. Local tests do not establish those backend properties |

Root J02 remains passing because it checks a direct first native Update. B06 exercises the service and the following write, which exposes the envelope defect. The J02 pass does not establish native-adapter compatibility.

### Why some failures remain unresolved here

The remaining issues cross adapter result contracts, ownership, retained pending state and existing gameplay callers. Releasing a queue after an adapter exception without tracking whether the write committed can permit a duplicate debit or grant. Treating an unavailable response as a failed transaction would violate the required transaction guarantees.

The latest isolated recovery implementation provides tested components, but promoting it alone would leave callers using volatile AddIncome, legacy receipt handling and incompatible shutdown expectations. This assignment preserves that separation and records the coordinated next repair. It does not claim a blanket architecture replacement is verified.

A real backend failure, outage, cached read, callback replay, request budget or competing-server lease cannot be certified with FakeStore. Those validation steps require an explicitly approved disposable-universe plan. No real DataStore calls were attempted.

## Assignment 006.12 recommendations

### First close local integration contracts

1. Use a disposable runtime composition with source hashes recorded before every run. Verify that each required ModuleScript matches its intended Git subject. Keep the existing visual QA instance unchanged.
2. Define operation identity, fingerprint, receipt result, pending outcome, durable income acknowledgment and shutdown completion semantics before modifying callers.
3. Add root acceptance for adapter acquisition/update/release exceptions, ownership-envelope continuity, repeated reconciliation, malformed committed payloads and same-revision disagreement. Keep every failing case above until resolved.
4. Integrate the reviewed recovery, receipt migration, journal, budget, scheduler and lease behavior incrementally in Mock mode. Review each isolated module against current root architecture. Preserve rollback checkpoints between passing increments.
5. Coordinate `src/server/ProfileService.lua`, `MockPersistence.lua`, `DataStoreAdapter.lua` and `StorageConfig.lua` with `CollectionService.lua`, `NightmareServer.server.lua` and `src/client/NightmareClient.client.lua`. Any shared operation types belong in the agreed shared source. New owning modules should follow the approved journal/scheduler boundaries rather than duplicate them.
6. Preserve CreatureAnimationService initialization and cleanup hooks while changing collection callers. Retire the old income loop only when the accepted scheduler is its sole owner. Settle elapsed income at defined mutation boundaries and retain stable retry identity.
7. Rerun every historical suite with subjects identified, all new root acceptance cases, actual gameplay hatch/place/replay, simultaneous requests, reconnect, departure during a write, overlapping server ownership and shutdown. Retain the intentional legacy refund control separately from root functional acceptance.

### Proposed backend validation gate

Obtain explicit approval for a named disposable test universe and place, account, isolated store/key namespace, write limit and cleanup procedure. This report grants no such approval.

Use test-only keys and preserve production API-access settings. Start with one profile and a conservative request cap. Verify persistence through complete server restart, same-ID replay, later revisions, callback retry, fresh and expired ownership, competing servers, metadata retention, budgets, partial outage recovery, journal acknowledgment and completed shutdown. Record actual request counts and store versions. Fault injection belongs in adapters and orchestration outside production source.

Stop if a duplicate grant, lost acknowledged income, stale-owner write, inconsistent receipt or unresolved ownership state occurs. Retain records and diagnostics for review. Cleanup must operate only on the approved namespace and requires the plan's explicit authorization. Roblox publication and asset uploads remain separately authorized actions.

Assignment 007 should begin only after active gameplay acceptance and the required backend gates pass, or after the owner explicitly accepts a documented narrower prototype scope. Cross-profile creature transfers require an additional transaction design because these single-profile tests do not establish atomic ownership transfer.

## Changed files and rollback

- `src/server/ProfileService.lua` contains the narrow production correction described above.
- `tests/persistence-audit/` contains the builder, accounting and recovery cases, reproduction README, evidence validator, six validator unit tests and preservation verifier.
- This report and `docs/evidence/assignment00611/` retain every result, source manifests, workspace baseline and verification.
- README and decision log link the blocked status and recommended next gate. Their original bytes were retained before appending the new entries.

No isolated candidate source was edited or promoted. No gameplay caller, animation reference, Rojo mapping, approved model or asset was changed.

The unchanged Git checkpoint supports rollback. Before discarding the correction, retain its diff and report, then restore only the inspected ProfileService change from `ad42c30` if rollback is authorized. Preserve the existing modified QA place, untracked concurrent work and historical evidence. No reset, clean, history rewrite or broad file replacement was performed.

## Validation, preservation and SHA-256

The [initial baseline](evidence/assignment00611/baseline.json) covers 638 tracked working-tree files and all 16 concurrent untracked files. The [workspace verification](evidence/assignment00611/workspace-verification.json) confirms 635 tracked files unchanged and exactly three intentional existing-file changes. Those three are ProfileService, README and decision log.

All approved creature and egg assets, Tucklet source/export/clip, CollectionService animation hooks, CreatureAnimationService, animation configuration, FULLMAP, protected backups, old candidate source and concurrent work retain their baseline hashes.

| File | SHA-256 and result |
| --- | --- |
| `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` unchanged |
| `backups/assignment007-20261229/Economy-0061-Isolated.rbxl` | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` unchanged |
| `backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl` | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` unchanged |
| `src/server/DataStoreAdapter.lua` | `1AE9D978E21BC13928F67DC86951ED753AE5FD69D39A222839BD1988398279A8` unchanged |
| `src/server/MockPersistence.lua` | `1C7C7A8DA69C97673499FB3AC8A497F6D043DB0565AD2850CE376D24932D2E0E` unchanged |
| Root ProfileService before | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| Root ProfileService after | `522642DAB7DD82488C53E598E97A2221FEF00F2128FB55490F0B78FDE0842D09` |

The before manifest pins 41 inputs. Before-gates and after manifests pin 42 each. Their verification includes frozen baseline source and the exact earlier builder bytes retained in scratch. No tested source changed after the final runs.

Additional checks passed.

- Rojo builds of the production project and audit harness.
- Six repository RBXL inspector unit tests.
- Six evidence-validator unit tests.
- Complete 48-capture parsing, case-count agreement, paired-run agreement and preservation verification.
- Secret scan with the existing narrow `.gitleaks.toml` configuration, with no leaks found.

The existing Fixture cannot inspect private production Mock records through its barrier-specific diagnostic accessor. RootRealMock assertions read the live service. Barrier and native-shaped cases provide stored records and call traces. This limitation is retained explicitly.

Fresh full-game multi-client, mobile, reconnect, hosted animation and real-backend performance tests were not run. The 006.10 runtime results remain historical evidence with preserved presentation bytes. This report makes no new visual acceptance or full-game readiness claim. Both audit Studio instances are stopped in Edit mode. Only generated local harness files were saved. The existing animation/visual place was inspected read-only.

## Official platform references checked

- [GlobalDataStore UpdateAsync](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync) requires callback retry safety and preserves user IDs/metadata through the callback return contract.
- [Data store limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits) documents request budgets, throttling and request queues.

These platform contracts informed the review. Their application to this game's actual Roblox backend remains an unexecuted acceptance gate.
