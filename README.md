# STEAL A NIGHTMARE

**Local prototype · Main scene and source checkpoint tracked through Git**

Hatch a strange little nightmare, put it to work in your bedroom base, then follow the sound of an alarm across the midnight courtyard. A mobile-first multiplayer Roblox collection simulator with playful scares, passive income and stealing.

Start with the [decision log](docs/DECISION_LOG.md) and [Prototype 001 specification](docs/PROTOTYPE_001_SPECIFICATION.md). The Tucklet hatch, placement, income and HUD loop has passed a historical single-client Studio Play check. Local mock persistence does not survive a server restart. Multiplayer validation, durable persistence and theft remain incomplete. `Place1.rbxl` preserves an earlier Milestone 003 state. The earlier Milestone 002.1 snapshot remains `STEAL-A-NIGHTMARE-Prototype-001.rbxl`.

## Current project and recovery

The authoritative playable baseline named in Assignment 007 is [Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl](Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl). Keep its embedded scene and approved assets intact. Building the root Rojo project alone does not restore the full map or imported assets.

The owner identified `Economy-0061-Isolated.rbxl` in Windows Temp as the working economy test. [Verified preservation copies](backups/assignment007-20261229/README.md) retain its saved file and a distinct newer auto-recovery file. [Offline reconciliation](docs/ASSIGNMENT_007_1_ECONOMY_RECONCILIATION.md) confirms that the saved file retains five isolated scripts replaced by root versions in auto-recovery. Both remain preserved. No verified canonical economy repair was selected.

Assignment 007.1 authorizes the first complete project checkpoint on `main` in [GitHub](https://github.com/TsmHabib03/STEAL-A-NIGHTMARE). See the [tracking and cleanup report](docs/ASSIGNMENT_007_1_GITHUB_MAIN_AND_CLEANUP_REPORT.md) for exact commit/push verification, file inventory and restore results. The [earlier 007 report](docs/ASSIGNMENT_007_PROJECT_CONSOLIDATION_REPORT.md) preserves the pre-checkpoint audit.

FULLMAP already embeds the earlier isolated proposal and mock test controls. Root persistence still differs. [Assignment 006.3](docs/ASSIGNMENT_006_3_PERSISTENCE_AND_MAIN_READINESS.md) reuses the approved Tucklet template, pedestal alignment and Egg preview in three root presentation scripts. A disposable FULLMAP copy passed the local static display, hatch, placement, income and HUD checks. Runtime idle, durable persistence and economy integration remain **BLOCKED**. I's 50-case regression passed twice, while broader persistence acceptance passed 36/50 and adapter readiness passed 1/8 in both runs. Do not bulk-sync either root or isolated source over the scene to resolve that difference.

## Authoritative development workflow

[Assignment 006.10](docs/ASSIGNMENT_006_10_TUCKLET_IDLE_INTEGRATION_REPORT.md) records user approval and integrates the unchanged Candidate01 with automatic spawn-time playback, cleanup and failure reporting. Two fresh local Studio sessions pass all 28 lifecycle checks, with actual bone motion, three measured wraps, zero pivot drift and preserved hatch/placement/income behavior. The mapped clip uses supported Studio-only registration because uploads remain prohibited. Hosted playback requires a separately authorized published asset. Final viewport captures remain blank. Earlier approval and integration status statements below describe their historical checkpoints.

[Assignment 006.9](docs/ASSIGNMENT_006_9_TUCKLET_CANDIDATE_REVIEW_PACKAGE.md) prepares the existing Candidate01 for user review with separate GIFs, synchronized front/profile comparisons, exact-data disposable Studio commands and an unapplied integration diff. [Open the local review page](docs/evidence/assignment0069-review/index.html). The final command procedure passes two loops and cleanup. Final Studio capture and automated browser UI validation remain unavailable. Candidate adoption and production integration remain pending separate authorization.

[Assignment 006.8](docs/ASSIGNMENT_006_8_TUCKLET_BREATHING_ADAPTATION_REPORT.md) adds an isolated translation/rotation breathing candidate and an original-versus-candidate comparison. The supported clip moves Puff through six bounded Play loops, with the approved geometry, rig, assets and FULLMAP preserved. Final corrected viewport captures remain blank, so visual breathing acceptance is **BLOCKED**. Candidate01 also reduces the original inflation. No production animation reference or startup changed. User review and explicit approval remain required before integration.

[Assignment 006.7](docs/ASSIGNMENT_006_7_TUCKLET_IDLE_ANIMATION_RUNTIME_REPORT.md) confirms that the approved idle contains scale-only breathing, which the saved Roblox clip loses. Independent client and server Play probes load and loop the clip while all five bones remain static. Hatch, placement, display bounds and continuing income pass the local regression. Faithful supported motion and spawn-time playback remain **BLOCKED**. Approved assets, root source and FULLMAP remain unchanged.

[Assignment 006.6](docs/ASSIGNMENT_006_6_PERSISTENCE_PRODUCTION_READINESS.md) adds unpromoted budget-aware income batching under `Assignment006-Isolated/Readiness0066`. Both fresh passes retain recovery 50/50, existing regressions 25/25 and closure 35/35, with 33/33 new cases and zero test timeouts. The six-profile native-shaped simulation conserves exact income using 158 UpdateAsync calls over six virtual minutes including drain. Historical controls remain 36/50, remediated assertions 24/25 and readiness 7/8. P10 completion semantics and J06 unproven legacy data are explicitly reconciled. Production caller integration, real backend verification and supported idle animation conversion remain **BLOCKED**. Root source and FULLMAP are unchanged. Do not integrate this candidate. [Assignment 006.5](docs/ASSIGNMENT_006_5_CRITICAL_PERSISTENCE_CLOSURE.md) remains the preceding baseline.

- `main` is the primary development branch. `origin/main` is its GitHub upstream. Preserve history and use ordinary reviewed pushes. Never force-push.
- The main playable scene is the root FULLMAP file linked above. Gameplay source lives in `src/server`, `src/client` and `src/shared`, mapped by `default.project.json`. The source-only build does not recreate Studio-owned scene assets.
- Approved creature source is `blender/models/NM001_Tucklet_v003.blend`, its interchange file is `blender/exports/NM001_Tucklet_v003.fbx`, and its atlas is under `assets/monsters/NM001_Tucklet_v003`. Approved egg source is `blender/models/Nightmare_Egg_v001.blend`, with matching exports and `assets/eggs/Nightmare_Egg_v001`. Retain rig, action and `.fbm` dependencies. Reuse these assets.
- Historical milestone places remain at their documented root paths. Important recovery states live in `backups/`. Isolated proposals under `Assignment006-Isolated` and visual QA under `Assignment006_2` are explicitly unpromoted historical work, outside root Rojo ownership.
- Develop a scoped change on the authoritative branch or a short-lived review branch. Inspect local changes first. Review production changes before integration. Record acceptance results and limitations, then make a documented assignment commit within the applicable authorization. GitHub is the remote backup destination. Confirm a successful push before relying on it for recovery.
- Generate disposable tests in ignored `scratch/<assignment>-<unique-id>/`. Do not create permanent independent project roots or new baseplates without a technical need. Record the relationship to FULLMAP, input hashes, test source, build command and output. Preserve useful evidence and exact fixtures before retiring generated files.
- Keep credentials and local environment files out of Git. `.gitleaks.toml` retains default secret rules, with a narrow documented exception for historical synthetic test lease GUIDs. Inspect a staged diff before committing.
- This checkpoint uses ordinary Git for its reviewed binary files. `.gitattributes` preserves bytes across platforms. LFS is intentionally unused for this bounded initial checkpoint. Review binary growth and any future LFS policy before adding it, with no automatic history migration.
- Roblox publication, asset upload, DataStore activation and promotion of unfinished economy changes remain separate actions requiring their applicable approval. A GitHub checkpoint does not grant those permissions.

## Recovering this checkpoint

Clone the existing GitHub repository into a clean recovery directory and check out the desired recorded revision. Verify `git status`, FULLMAP and recovery-manifest SHA-256 values, then open a disposable scene copy with automatic sync disconnected. All checkpoint binaries are ordinary Git blobs, with no LFS downloads required. Test gameplay separately. A successful file restore does not prove transaction correctness or durable player-data persistence.

Use `git log --oneline --decorate` to identify assignment checkpoints. Revert an approved code change with a new reviewed commit. Do not rewrite history or restore an old player-data snapshot over later legitimate transactions. Git protects the committed local files, not unsaved Studio edits, Play memory, unrelated Temp files or cloud player data.

## Reading guide

| Document | What to find there |
| --- | --- |
| [Game design](docs/GAME_DESIGN_DOCUMENT.md) | First session, world, progression and economy assumptions |
| [Gameplay systems](docs/GAMEPLAY_SYSTEMS.md) | Requirements A–P, state transitions, failure cases and acceptance checks |
| [Monster database](docs/MONSTER_DATABASE.md) | Species IDs, egg odds, production briefs and research notes |
| [UI and UX](docs/UI_UX_DESIGN.md) | Touch layouts, focus, actions, accessible cues and recovery screens |
| [Art direction](docs/ART_DIRECTION.md) | Silhouettes, palettes, sound, environment and Blender handoff |
| [Technical architecture](docs/TECHNICAL_ARCHITECTURE.md) | Luau boundaries, requests, server decisions, saving and official sources |
| [Development roadmap](docs/DEVELOPMENT_ROADMAP.md) | Approval gates, dependencies, test matrix and release checks |
| [Decision log](docs/DECISION_LOG.md) | Confirmed scope, proposals, unknowns and change history |
| [Agent instructions](AGENTS.md) | Standing rules for future Codex work |

## Workspace and future workflow

- **Codex Desktop and Git** — inspect local changes, read the relevant design documents, plan a small change, review the diff and preserve history. The local project has its own Git root on main. Git does not retain empty directories on its own.
- **Luau and Rojo** — gameplay source currently lives in `src/client`, `src/server` and `src/shared`. The [local project file](default.project.json) maps these folders. Verify the target before live sync. Keep authored Studio objects outside code-owned paths.
- **Roblox Studio and Studio MCP** — after approval, verify the active place, inspect the DataModel, test with multiple clients and check mobile layouts. Publishing requires separate explicit approval.
- **Blender and Blender Python** — reserve `blender/models` for source scenes, `blender/scripts` for future tooling and `blender/exports` for interchange files. Store reviewed assets by discipline in `assets/monsters`, `assets/eggs`, `assets/environments`, `assets/animations`, `assets/audio` and `assets/ui`.
- **Evidence** — use `references/screenshots`, `references/videos` and `references/research` for permitted supporting materials. Reserve `tests` for future checks. The written test plan lives in the roadmap.

Review the proposed exposure, replacement, capacity and disconnect rules before implementation. Design review does not authorize gameplay work.

## Initial Assignment 006.11 persistence audit

The [persistence acceptance closure report](docs/ASSIGNMENT_006_11_PERSISTENCE_ACCEPTANCE_CLOSURE_REPORT.md) retains the initial blocked audit and a final verification addendum. The original audit kept changes local while recovery gates were failing. The following section records the subsequently verified local repair.

## Current local persistence verification

The [repair and verification report](docs/ASSIGNMENT_006_12_PERSISTENCE_REPAIR_REPORT.md) supersedes the local blockers in the initial 006.11 audit. Current root source passed 217/217 case executions twice, separate-process simulated recovery and offline gameplay/animation regression. Mock remains selected. DataStore readiness remains BLOCKED pending an explicitly approved target-universe plan and backend validation. No multiplayer ownership-transfer implementation or Roblox publication is authorized by this checkpoint.
