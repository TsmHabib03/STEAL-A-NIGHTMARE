# Assignment 007.1 — GitHub main and safe cleanup

29 December 2026. **Initial complete-project checkpoint pushed successfully.** Final clone, cleanup and validation results are recorded below. Economy integration remains blocked.

## Scope and authority

The owner's Assignment 007.1 attachment explicitly authorizes tracking the real project, preserving existing history, establishing upstream `main`, ordinary commits/pushes and verified duplicate cleanup. The existing GitHub repository is public. No Roblox upload/publication, DataStore activation, FULLMAP replacement, protected backup deletion or unfinished repair integration is authorized by this assignment.

Read project rules, README, roadmap, Prototype 001 specification, decision log, the 007 inventory and full H/I/J investigation reports. The [new baseline](evidence/assignment0071-baseline.json) captures the initial 357 workspace files, Git identity and existing local modifications before this assignment's changes.

## GitHub and main establishment

- Repository root remains `C:\Users\Habib\STEAL-A-NIGHTMARE`.
- Origin remains [TsmHabib03/STEAL-A-NIGHTMARE](https://github.com/TsmHabib03/STEAL-A-NIGHTMARE), with the original HTTPS fetch/push URL unchanged.
- Local branch was already `main`, so no rename or new repository was needed.
- Existing ancestor commit is `59ddbdede46fe4ea728843e1444552bf420d556e`, “Document Prototype 001 design review and prepare scoped Rojo project”. Preserve it as an ancestor of the complete-project checkpoint.
- Git transport successfully advertised no refs, including requested `refs/*` and `refs/pull/*`. GitHub branches and tags APIs returned empty arrays. Its matching-heads API returned HTTP 409, “Git Repository is empty”. Together these establish the observable repository is empty. Unadvertised server-internal refs cannot be enumerated from this client.
- Authenticated GitHub permissions include push and admin. The initial push dry run succeeded. The current GitHub default branch is already named `main`, so no settings write is needed if it remains so after the actual push.
- No force operation, branch deletion, history rewrite or replacement remote is used. If the remote gains unexpected history before pushing, re-inspect it and stop the conflicting push.

<!-- GIT_RESULT_START -->
The complete-project checkpoint is `2b23d3f382284aead22264f67b89e0fc19e833b5`, “Track complete prototype, protected assets and economy recovery evidence”. Its parent is the preserved original design commit. The ordinary initial push succeeded and created remote `main`. Upstream is `origin/main`. GitHub advertised remote HEAD and `refs/heads/main` at the checkpoint hash, with HEAD pointing to main. GitHub API still reports main as its default branch. No default-branch settings change was needed.

The checkpoint tracks 373 files. A follow-up documentation/tooling commit records the actual restore and cleanup evidence. Its exact revision is available through `git log -1` and the remote main ref, avoiding a self-referential commit hash in this report. No production code or asset changes are part of that follow-up.
<!-- GIT_RESULT_END -->

## Tracking and binary policy

Track reviewed source/configuration, authored Blender scenes and generators, approved Tucklet v003 and Nightmare Egg v001 source/export/atlas dependencies, historical milestones, both unresolved economy backups, reports/evidence, and harness/build/reproducibility files. The paths retain their existing ownership. No `src` or Rojo mount is moved or changed.

All pre-existing project files were reviewed by inventory category. Numerous assets and source copies are intentional fixtures, versioned provenance or required import-sidecar paths. Git deduplicates identical ordinary blobs without removing those required filesystem identities. No blanket exclusion of isolated, backup, FBX or `.fbm` material is used. The stale smoke test is retained as historical material, with its existing documented limitation.

The largest initial file is 6,250,955 bytes. This bounded approximately 193 MB checkpoint uses ordinary Git blobs. LFS 3.7.1 is installed but no LFS pointer policy is enabled. This avoids an additional object-store restore dependency for the initial checkpoint. Future binary growth may justify a reviewed scoped LFS policy. No history migration is performed. The active Git LFS hook may run with zero selected objects.

`.gitattributes` disables text conversion for this captured mixed-line-ending state and marks known binary formats as binary. This preserves source and protected-file bytes through staging and cloning. `.gitignore` retains Studio-lock/cache/scratch/log exclusions and adds local environment, private-key/container and local-configuration exclusions. It does not hide production code, approved assets, scenes, reports or backups.

The [checkpoint tracked inventory](evidence/assignment0071-tracked-inventory.json) records path, size, blob ID and SHA-256 for the staged data checkpoint. It explicitly excludes its own subsequently added output and final evidence files. `git ls-files` enumerates the complete current tree. [Repository verification](evidence/assignment0071-validation.json) checks production tracking and essential-file ignore behavior. No unexpected untracked production files remain.

## Secret review

Gitleaks 8.30.1 was obtained from its upstream GitHub release and its ZIP digest verified. A full project scan excluding Git internals and downloaded scratch tools found 253 generic-key matches. Each was reviewed against the original line. All are synthetic `Token` or `LeaseToken` GUIDs generated by the historical in-memory harnesses, across eight immutable result files. No report file was edited to erase evidence.

`.gitleaks.toml` retains the default rules and narrowly allows only those field-shaped GUID lines in the eight named historical files. The reviewed scan returned zero matches. A separate default-rule scan of 416 extracted script entries from the 41 unique place contents also returned zero matches. [Review evidence](evidence/assignment0071-secret-review.json) records every disposition without copying candidate secrets. Pattern matching cannot prove that every opaque binary contains no secret. No credentials or local environment files were selected for tracking.

## Economy reconciliation and main experience

The [reconciliation report](ASSIGNMENT_007_1_ECONOMY_RECONCILIATION.md) and [complete comparison](evidence/assignment0071-economy-comparison.json) establish the differences between the saved economy and auto-recovery files.

Both Economy files have the same hierarchy of 2,921 instances and 13 scripts. Five of 1,932 property columns differ. The changes are five scripts, camera transform/focus and Instance unique IDs. The owner-identified saved file retains the isolated snapshot-accounting proposal and approved creature/egg presentation. The newer auto-recovery matches root source in all ten mapped scripts and lacks five isolated changes. No verified completed economy repair can be selected from these inputs. Both backups remain intact and tracked.

FULLMAP remains the initial authoritative playable scene, at SHA-256 `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B`. Offline inspection reveals that it already contains the earlier isolated proposal and instrumented mock controls. This is existing embedded state, preserved unchanged. It is not identical to root source and is not a verified transaction-safe release. I remains a separate candidate. J remains BLOCKED. No source was merged, synced or promoted.

The offline decoder checks framing, counts, source and hierarchy, while hashing unknown property arrays completely. Its six synthetic tests pass. Lune's full decoder was tried and rejected the modern Content type 3, so no reserialized place was used. Geometry and runtime correctness are outside the bounded offline inspection claim. Open Economy and visual QA Studio sessions were left untouched.

## Place classifications and cleanup

All 52 places from Assignment 007 were inspected. The [classification evidence](evidence/assignment0071-place-classification.json) records paths, hashes, contents, purpose and disposition. Initial classes are one authoritative place, ten historical milestones, four required-recovery places, 32 required-reproducibility places and five redundant duplicates. The visual QA copy is retained for reproducibility and drift investigation. No empty disposable baseplate was established.

The [cleanup manifest](evidence/assignment0071-cleanup.json) selects exactly five external duplicates after complete hash comparison and a dependency/process-path review.

| Temp-relative file | Bytes | Retained replacement |
| --- | ---: | --- |
| `Dreamyard005-1848/Final005.rbxl` | 2,690,273 | Root `Forgotten-Dreamyard-005-Isolated.rbxl` |
| `Dreamyard005-1848/ReviewCheck.rbxl` | 2,690,273 | Same protected root snapshot |
| `san-final-check.rbxlx` | 45,951 | `tests/fixtures/assignment006/Source.rbxlx` |
| `steal-nightmare-asset-check.rbxlx` | 45,951 | Same tracked fixture |
| `steal-nightmare-check.rbxlx` | 45,951 | Same tracked fixture |

The fixture is copied byte-for-byte from the identical original SAN-006 temporary `Source.rbxlx`, which is retained. None of the five candidates has an active Studio reference or an executable/configuration dependency in the inspected project. Historical inventories remain immutable. The manifest provides each former absolute path and exact restoration mapping. File presence at those old Temp paths is no longer necessary for replaying historical evidence. No unique tested code or scene content is discarded.

Deletion is gated on an actual push and a clean remote clone with matching survivor hashes. Exact paths must resolve inside the named project Temp locations. Rehash immediately before deletion. Use non-recursive PowerShell `Remove-Item -LiteralPath` for the five files only. Do not remove their parent directories, unrelated copies, locks, archived recovery or audit-import directories.

<!-- CLEANUP_RESULT_START -->
Removed all five listed external duplicates after the pushed replacements and fresh clone passed their hash checks. Gross recovered bytes are **5,518,399**, approximately **5.26 MiB**. The new canonical XML fixture occupies 45,951 bytes, giving **5,472,448 bytes** of net deduplication before audit/documentation growth. No existing workspace file or parent directory was deleted. The final manifest records the checkpoint, deletion time, hashes and every restore mapping.
<!-- CLEANUP_RESULT_END -->

All ten historical root milestones and both important economy backups remain. All approved Blender sources, FBX exports, texture sidecars, rigs/actions, reports, I/H/J sources/tests and all uncertain external material remain. The two duplicate-looking Tucklet places are preserved because their historical recovery identity is unresolved. Exact duplicate bytes alone did not override protected status.

## Validation, storage and recovery

<!-- VALIDATION_RESULT_START -->
The [fresh remote clone](evidence/assignment0071-remote-restore.json) reproduced all **373 initial-checkpoint tracked files**, with **zero byte mismatches** and a clean worktree. Both Economy backups and the two deletion-survivor files were independently verified in that clone before cleanup. GitHub HEAD/main, local main and origin/main agreed at the recorded checkpoint.

The [007.1 verifier](../tools/Test-RepositoryCheckpoint.ps1) passed protected-input, history, branch/upstream, remote-equality, essential-file tracking/ignore and completed-cleanup checks. All **352 unchanged initial non-lock inputs** match their baseline hashes. The only pre-existing workspace files edited during this assignment were `.gitignore`, README and the appended decision log. Historical pre-existing modifications were included in the authorized project checkpoint without changing their bytes.

The root source-only Rojo build succeeded into ignored scratch. The offline inspector's six synthetic tests passed. Project/embedded-script secret scans passed after the documented false-positive review. No live sync, Studio save, Play action, DataStore call or gameplay acceptance test was performed. Two historical reports retain four whitespace warnings, including intentional Markdown hard breaks and final blank lines. Assignment0071 changed-file whitespace checks pass. `git fsck --full` reports no corruption and one harmless dangling staging blob from the pre-commit attribute revision, which was left unpruned.

Local Markdown links, final file tracking and byte equality are rechecked before completion. Reproduce the repository checks with `./tools/Test-RepositoryCheckpoint.ps1`, adding `-RestoreRoot <fresh-clone-path>` to compare every tracked file and `-RequireCleanup` to verify the manifest's local duplicate removals. `-RequireCleanWorkingTree` adds a clean-worktree gate. The script returns JSON and does not modify files or Git state.

<!-- STORAGE_START -->
| Scope | Before files | Before bytes | After files | After bytes |
| --- | ---: | ---: | ---: | ---: |
| Workspace excluding Git and scratch | 357 | 192637079 | 383 | 193297574 |
| Original external file cohort | 131 | 43105079 | 126 | 37586680 |
| Combined project files | 488 | 235742158 | 509 | 230884254 |

Logical lengths measured at 2026-12-29T07:45:52.427848+00:00. Gross deleted duplicate bytes are 5,518,399. The workspace grew by 660495 bytes from the retained fixture and audit/report/tool files. Separate local Git storage grew from 76056 to 173404054 bytes at the recorded checkpoint/staging measurement, before the final evidence commit. Final commit/ref bookkeeping adds further small overhead. [Detailed measurement](evidence/assignment0071-storage-after.json) defines the fixed cohort and exclusions.
<!-- STORAGE_END -->

Workspace measurements exclude `.git` and ignored scratch. External measurements use the fixed original 131-file project/recovery cohort. Git storage is measured separately, because tracking the previously untracked binaries intentionally consumes local object storage. The checkpoint is a version-control and recovery improvement. It does not produce an overall disk-space reduction after adding Git history. Inspection downloads and the temporary restore clone are disposable assignment scratch and excluded from permanent project totals.
<!-- VALIDATION_RESULT_END -->

Validation must compare every unchanged initial workspace input except the explicitly edited README, decision log and ignore rules. Production source, root Rojo mapping, FULLMAP, milestones, recovery files and all approved assets must match their baseline hashes. A fresh GitHub clone must reproduce the checkpoint bytes with a clean status. Run a source-only Rojo build into scratch, without starting a sync server or modifying a Studio scene.

Ordinary Git stores all checkpoint binaries directly. Recover by cloning GitHub at a documented assignment revision, checking the manifest hashes and opening a disposable copy of FULLMAP with sync disconnected. Keep the unresolved saved Economy and auto-recovery states separate. A file restore and source-only build do not validate actual gameplay or persistent player data.

The earlier 007 integrity scripts intentionally bind themselves to pre-007.1 HEAD/config/index and old Temp-file presence. They remain historical test tools and should not be rerun as if those assertions applied after this authorized checkpoint/cleanup. New 007.1 verification uses the new scope and explicit deletion manifest. No old evidence is overwritten.

## Future workflow and risks

The [README](../README.md) now documents main/origin/main, the exact scene/source/approved-asset locations, historical snapshots, recovery, bounded isolated tests, reviewed assignment commits and remote backup verification. Future disposable tests use unique ignored scratch directories with input manifests and preserved evidence. No independent permanent project root or baseplate is created without technical need.

Remaining risks include the known root accounting defect, the earlier embedded FULLMAP proposal and test controls, J's compatibility blockers, visual QA Edit drift, unsaved Studio scene/draft state, opaque binary secret-scan limits and unvalidated gameplay/multiplayer/device/cloud behavior. Only the selected tracked project is backed up remotely. Unrelated Temp data and unsaved Studio memory are outside Git. Preserve and resolve those separately.

Final verification of the published follow-up passed **763 checks**, including a clean worktree and exact byte restoration of all **381 tracked files**. The checkpoint/evidence commits were `2b23d3f` and `0fa1956` at that check. Automatic approval review then rejected recursive removal of `scratch/assignment0071`, giving only “blocked by policy”. No part of that rejected command ran. The ignored inspection downloads and disposable verification clone remain locally, occupying approximately 333 MiB. The five manifested external duplicate removals had already succeeded. The dated storage sample excludes scratch and predates this limitation note.

This assignment establishes version control and verified file recovery. It does not complete the accounting repair, approve integration, validate DataStore durability or authorize a Roblox release.
