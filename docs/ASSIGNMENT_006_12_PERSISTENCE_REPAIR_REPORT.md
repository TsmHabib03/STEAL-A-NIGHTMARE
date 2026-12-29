# Assignment 006.12 — Local persistence repair and verification

## Verdict and boundary

**PASS for the local Mock and injected-store acceptance suite. DataStore readiness remains BLOCKED.**

Verified on 2026-12-29 with Studio 0.751.0.7511605, starting from `main` at `ad42c30cf87aeedf6b677e08f3b099b6162b0834`. This report records the follow-through on the verified persistence defects discovered by the [006.11 audit](ASSIGNMENT_006_11_PERSISTENCE_ACCEPTANCE_CLOSURE_REPORT.md). The approved designs, Nightmare Egg v001, Tucklet assets and 006.10 animation source remain unchanged.

The final ten test families passed **217/217 case executions**, then **217/217 in fresh Play**. There were **zero unexpected runner timeouts**. Historical assertions overlap across families. These counts represent executions, with ten families repeated twice. They do not represent 434 independent scenarios.

No Roblox DataStore connection or write was made. StorageConfig still selects Mock. No experience or asset was published or uploaded. Source checkpointing does not authorize backend activation or multiplayer ownership-transfer implementation.

## Reproduction and verified causes

The initial 006.11 audit ran before any source edits. It reproduced 36/50 root persistence-control outcomes twice. The newer candidate passed its explicit local contracts, while historical shutdown and receipt assumptions reproduced their documented failures. Its success had not established compatibility with gameplay callers.

The subsequent root baseline contained the narrow accounting correction from 006.11. Fresh captures are retained in `docs/evidence/assignment00612/before-*.json`.

| Baseline family | Passed / executed | Finding |
| --- | --- | --- |
| Recovery | 49/50 | The old refund negative control correctly stopped reproducing after the accounting correction |
| Persistence controls | 42/50 | Receipts, shutdown and recovery still failed |
| Root adapter review | 2/8 | Mock and DataStore callback contracts remained incompatible |
| Recovery gates | 8/12 | Root exceptions and ambiguous outcomes still failed |
| New repair cases | 0/8 | Pending reconciliation, receipt invariants and corrupt-load checks were absent |
| Accounting | 16/16 | The narrow 006.11 accounting repair already passed |
| Historical remediated persistence | 24/25 | Historical shutdown assertion conflated admission with completed draining |
| Historical readiness | 7/8 | Historical receipt fixture did not model the stored legacy hatch receipt |
| Existing reliability, closure, explicit persistence, explicit readiness, production model | 126/126 | Candidate controls retained their passing boundary |

The pre-repair captures total 303 executions. Failed cases and diagnostic messages remain in the [complete case ledger](evidence/assignment00612/CASE_RESULTS.md).

The verified causes were as follows.

- Queue ownership had several cleanup paths. Adapter exceptions could bypass release or leave an outcome misclassified. Reentrant mutations and waits lacked a uniform bounded contract.
- Ambiguous responses could be reconciled against an old successful revision or a receipt alone. The service lacked a complete pending proposal that fenced the expected revision, payload and writer.
- Receipts were not an enforced operation contract. A caller could replace prior outcomes, and legacy hatch receipts differed from the proposed operation format.
- Flush treated snapshot income and newer income as one amount. Replacing the live profile from a stored snapshot could refund debits or lose earnings.
- Acknowledged income existed only in the process until a checkpoint. A durable-adapter design needed an idempotent same-key income watermark, with pending earnings kept separate from spendable coins.
- The active Mock differed from UpdateAsync behavior. Missing records, associations, stale writers, ambiguous results and released leases were inconsistent with the proposed service.
- Gameplay still used the old income loop and final-save ownership. Integrating only ProfileService would leave that caller contract unresolved.

## Implemented source changes

| File | Change |
| --- | --- |
| `src/server/ProfileService.lua` | Bounded queue admission, one exception-safe cleanup path, adapter exception handling, pending proposal reconciliation, operation receipts, stored-shape checks, income journal integration, explicit reconciliation and shutdown completion |
| `src/server/DataStoreAdapter.lua` | Lazy connection, injected-store seam, nil initialization, three callback return values, writer fencing, replay-safe release, revision checks, same-key income update and shared admission gate |
| `src/server/MockPersistence.lua` | Volatile in-memory store using the same adapter contract, without connecting to DataStoreService |
| `src/server/IncomeJournal.lua` | Integer validation, sequence and total watermark, duplicate batch recognition and checkpoint application |
| `src/server/ReceiptMigration.lua` | Explicit migration and replay checks for legacy starter receipts |
| `src/server/IncomeSchedulerService.lua` | Bounded workers, fractional accrual, immutable submitted batches, checkpoint scheduling, retry limits, capacity and circuit status |
| `src/server/PersistenceBudget.lua` | Shared token bucket with injected platform-budget observations and no internal request queue |
| `src/server/PersistencePolicy.lua` | Explicit local scheduling and capacity choices |
| `src/server/PersistenceLifecycleService.lua` | Sole gameplay income scheduling, admission fencing, departure retry and shutdown drain ordering |
| `src/server/CollectionService.lua` | Connect gameplay to the lifecycle owner, submit operation IDs and fingerprints, use collision-resistant creature IDs, expose pending earnings separately |
| `src/client/NightmareClient.client.lua` | Reuse the hatch operation ID for retries and show pending earnings without adding them to spendable coins |
| `src/server/StorageConfig.lua` | Queue and shutdown deadlines. Mock remains selected |

The repair adapts the previously tested isolated modules. It leaves their historical source and fixtures intact. Test adapters, explicit barriers, fake clocks, failure injection and generated runtime scripts live outside production source.

### Transaction and queue invariants

Queue callbacks execute through xpcall and one unconditional ownership-release path. Acquisition waits have a deadline and same-coroutine reentry is rejected. An external adapter call that never resumes still requires the adapter or platform to return. A queue waiter timing out does not cancel a submitted write or prove that it failed.

A pending write retains its full proposal and expected revision. Reconciliation requires the matching writer, revision and canonical payload. An ambiguous response remains unresolved until confirmed. A prior successful revision cannot confirm a newer transaction. Other players retain independent queues.

Existing receipt outcomes are immutable. An operation replay returns the recorded result without rerunning its transform. A changed fingerprint is rejected. Receipt capacity remains 64, with explicit refusal of a new operation at capacity. No retained receipt is evicted. This favors safety and leaves long-lived receipt capacity as an availability limitation before additional repeatable purchases are introduced.

### Income and Flush

Pending scheduler earnings are displayed separately and are unspendable. Submitted batches preserve their sequence and amount across ambiguous responses. The same-key ledger records acknowledged total and applied total. A checkpoint adds only the unapplied difference to Coins. Reconciliation and retries preserve both totals.

Snapshot accounting preserves income that arrived while a gameplay write yielded. Failed Flush does not roll back newer earnings. Mutation transforms stage their changes and cannot partially grant a creature or debit currency before acceptance. Legacy direct AddIncome remains supported for compatibility. Gameplay now uses the journal-backed scheduler path.

Mock remains volatile across a fresh store instance. A process crash can lose unacknowledged pending earnings. The journal's persistence properties require a functioning durable backend and are validated locally with exported records and injected stores.

### Policy choices requiring later operational validation

The local policy uses six profiles, two workers, 15-second income batches, 45-second scheduler checkpoints, four retry attempts, a 30-second retry cap, 60 locally admitted requests per minute, burst capacity two and a platform-budget reserve of ten. Maximum rate is three coins per second and pending capacity is one billion coins. These conservative choices are configurable implementation decisions. They are not verified Roblox capacity guarantees. They require a target-universe load and budget plan before activation.

## Final deterministic results

| Family | First fresh Play | Second fresh Play |
| --- | --- | --- |
| Recovery | 50/50 | 50/50 |
| Accounting | 16/16 | 16/16 |
| New repair cases | 8/8 | 8/8 |
| Lifecycle ownership | 5/5 | 5/5 |
| Recovery gates | 12/12 | 12/12 |
| Explicit persistence contracts | 25/25 | 25/25 |
| Adapter and readiness contracts | 8/8 | 8/8 |
| Closure | 35/35 | 35/35 |
| Reliability | 25/25 | 25/25 |
| Scheduler and budget model | 33/33 | 33/33 |
| Total | **217/217** | **217/217** |

The old refund negative control now targets the immutable old implementation in `tests/persistence-repair/fixtures/`. Functional recovery assertions target current root source. Stronger shutdown completion and legacy receipt fixtures retain their separately documented contracts. Historical failing assertions remain in the before evidence.

An intermediate build failed eight accounting, retry and shutdown cases. The exact-payload check rejected an unchanged stored baseline after a definitely failed attempted write. The corrected resolution preserves the unchanged baseline as retryable and retains disagreement as pending. All eight cases passed after that correction. Intermediate captures remain included. Across baseline, intermediate and final runs, 45 captures contain 980 executions and zero unexpected runner timeouts.

### Separate operating-system process

The writer exported a locally simulated committed purchase while its response and immediate reconciliation were unavailable. It returned Unknown with local revision one and exported stored revision two, Coins 103, one creature and a receipt. The writer process exited.

A newly launched Studio process loaded that record into an injected store. After simulated lease expiry, replay did not invoke the mutation transform. It retained one creature and receipt result PROCESS_REWARD. A subsequent seven-coin income batch and checkpoint produced Coins 110, revision three and ledger total/applied 20/20. See `process-write.json`, `process-read.json` and `process-identity.json` in the evidence folder.

Several initial Studio launches exposed no document window. Closing the saved disposable persistence-test instances allowed a fresh process to load. This startup failure is recorded separately from runner timeouts. The visual QA and autorecovery Studio instances were preserved.

### Actual gameplay and presentation regression

An offline copy of the approved gameplay place received exact current root source. The 97 approved animation keyframes and 485 poses were checked against the source XML. Both fresh Play sessions passed ordinary client hatch, placement and same-operation replay. A normal server Script observed acknowledged gameplay income and a successful checkpoint with one creature.

All 28 established animation runtime checks passed in both sessions. Both client observations completed three loop wraps with one track and zero pivot drift, recording 660 and 486 RenderStepped samples. The real deadline tests rejected delayed loading and retained zero tracks. No animation service, config, asset reference or approved motion data changed.

Two initial observer probes used outdated creature-name assumptions and failed to find the model. The replacement test derives the display name from the returned creature ID. A direct tool-context require also failed to observe gameplay's loaded profile. The ordinary server-Script probe observed it and completed the checkpoint. These diagnostic probes are not counted as passing cases.

## Reproducible local procedure

1. Build with `tests/persistence-repair/BuildHarness.ps1 -OutputRoot scratch/<new-directory>`. An optional SourceRoot selects a preserved pre-repair source directory. It never selects a Roblox backend.
2. Open the generated Harness.rbxl in a disposable Studio. Verify PlaceId and GameId are zero and Config selects Mock. Leave the generated startup runner disabled.
3. Start fresh Play for each family. Call `require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, group)` in the Server DataModel. Use nil for recovery, then Accounting, Repair, Lifecycle, RecoveryGate, GameContractPersistence, GameContractReadiness, GameClosure, GameReliability and GameProduction.
4. Poll without arguments until Complete, with a bounded external suite deadline. Fetch every case using `poll(first, count)`, with count at most five. Each case has an eight-second runner deadline and cleanup has three seconds. Re-run all families in fresh Play.
5. In a separate fresh Play, execute ProcessWrite.command.lua. Export only its returned simulated record to a new ProcessSeed ModuleScript in a new generated place. Exit the writer process. Open that place in a new Studio process and execute ProcessRead.command.lua. The reader intentionally simulates expiry and uses an injected local store.
6. For gameplay, run PrepareRuntime.py with an approved local place and a new output directory. Open its Game.rbxl. Execute the numbered install commands in Edit. Install the existing 006.10 failure and deadline controls, RuntimeChecks.server.lua and GameplayPersistence.server.lua as separate test scripts. Start Play, run the existing gameplay client command, then ObserveAnimation.client.command.lua. Release the existing Continue barrier after observation starts. Inspect all output values and repeat in fresh Play.
7. Validate complete paged captures using PrepareEvidence.py. The script rejects missing, duplicated or inconsistent case pages. Preserve intermediate failures when preparing the evidence.

## Remaining limitations and next gate

- Real UpdateAsync retries, budgets, backend ambiguity, server crashes, lease takeover and reconnect durability remain untested. Backend readiness is BLOCKED.
- Real serialization, profile size, sparse placement keys and association/metadata round trips require backend validation. The injected store cannot establish those platform properties.
- No multi-client or multi-server Studio acceptance was run. Six-profile concurrency and budget behavior use explicit local models. Touch and low-end device performance acceptance remain pending before gameplay release.
- The receipt cap needs a lifecycle policy before recurring operations are added. There is no receipt eviction or transaction archive.
- Submitted platform operations cannot be safely cancelled by a local timeout. Shutdown has a finite 25-second attempt budget and can report incomplete drain.
- Pending unacknowledged earnings are not a durable entitlement. Circuit and capacity recovery require operational monitoring and a validated resume policy.
- The approved hosted animation still needs its separately authorized upload and reference update for a hosted runtime. Local Candidate01 behavior remains accepted.
- Cross-profile creature transfers and stealing need their own server-authoritative transaction design and acceptance. Single-key profile acceptance does not establish transfer atomicity.

The recommended next persistence step is an explicitly approved disposable-universe validation plan naming universe, store, isolated key prefix, test accounts, request budget, cleanup policy and stop conditions. Keep Mock selected until that plan is approved and executed. Then test real reconnects, two writers, lease expiry, uncertain responses, shutdown and an exported-record rollback rehearsal. Obtain multiplayer implementation approval separately.

## Preservation, checkpoints and rollback

The hash verification artifact records every tracked baseline file, scoped source change and preserved concurrent file. It covers FULLMAP, protected snapshots, approved assets and unchanged animation sources. Final harness input hashes, gameplay preparation hashes and evidence hashes are retained alongside it.

Retain the existing `ad42c30` checkpoint. A scoped source commit can be reverted with a normal revert after checking subsequent concurrent changes. Source rollback is safe while Mock is selected and no durable records have been migrated. A later backend rollout needs a separate data-compatibility rollback plan. Never overwrite persisted records with an old place or source snapshot.

No force push, history reset, asset replacement, stored-data deletion or Roblox publication is part of this work. The scoped source checkpoint and ordinary push follow the completed local validation gates. Backend and multiplayer acceptance remain activation and implementation gates. The final commit and advertised remote equality are verified in the completion response. A pre-checkpoint local recovery archive also retains the scoped patch and new files.

Final supporting checks passed the root and harness Rojo builds, fourteen Python unit tests, documentation-link checks and git diff --check. Gitleaks completed with zero findings using the existing narrow configuration. SHA-256 verification preserved 628 of 638 tracked baseline files, with ten intended tracked source/documentation changes. All sixteen concurrent untracked files and the concurrent QA place's starting hash were preserved. New source, fixtures, manifests, results and scripts have their own hash inventory in the evidence folder.
