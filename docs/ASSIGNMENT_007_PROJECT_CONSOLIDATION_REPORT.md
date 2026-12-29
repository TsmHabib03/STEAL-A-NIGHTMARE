# Assignment 007 — Project consolidation and version-control audit

29 December 2026. Local inspection, preservation and documentation completed. No destructive cleanup qualified. GitHub restoration of the current working project remains unavailable because its code, places, assets and evidence have not been committed or pushed. Those operations were explicitly excluded.

## 1. Executive result

- Found the owner's file at `C:\Users\Habib\AppData\Local\Temp\Dreamyard-Economy-ee7d4ccd\Economy-0061-Isolated.rbxl`. Windows confirms it is open in Studio PID 6816, in Edit mode.
- Preserved a verified copy of that saved place and a distinct newer auto-recovery place in [backups/assignment007-20261229](../backups/assignment007-20261229/README.md). Neither original was moved or modified. Copying these two unique external recovery states into the project is intentional preservation.
- Kept [Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl](../Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl) as the authoritative playable baseline specified by the attached plan. The owner's economy copy remains a separately identified working test. No promotion decision was inferred from its timestamp or filename.
- Inventoried all 336 initial workspace files and 131 external files in the stated scope. These include 52 place files and four lifecycle locks. All initial non-lock files were SHA-256 hashed.
- Identified 28 byte-duplicate groups with a theoretical redundant-byte upper bound of 16,900,655 bytes, approximately 16.12 MiB. None qualified for deletion under the recovery, reproducibility and snapshot restrictions.
- Removed zero files and moved zero existing files. Deletion savings are zero bytes. Added recovery copies, audit tools, evidence and documentation. Exact measured totals appear in section 8.
- Verified 332 unchanged workspace files and 129 unchanged external files. The only two changed pre-existing files are the intended README update and appended decision-log entry. Four Studio locks are excluded from hash assertions.
- Left all Studio sessions, the visual QA copy, root Rojo source and configuration, isolated proposals, approved assets and protected snapshots intact. No DataStore activation, integration, publishing, upload, staging, commit or push occurred.

### Important working-state qualification

The Economy saved file was last written on 28 December at 14.56 UTC. Its auto-recovery file was written on 29 December at 07.10 UTC. They have different hashes. The newer timestamp alone does not establish correctness.

Read-only inspection found that all ten root-mapped scripts in the open Economy Edit DataModel match root source after CRLF-to-LF normalization. Five differ from the earlier `Assignment006-Isolated/src` files. They are ProfileService, MockPersistence, CollectionService, CreatureModel and NightmareClient. The visual QA Edit DataModel has the same ten root matches. The earlier [006.2R report](ASSIGNMENT_006_2R_ASSET_INTEGRATION_REPORT.md) independently documented visual Edit divergence.

This audit preserves the owner's identified saved file without asserting that the current live Edit state or the auto-recovery snapshot is the intended latest working behavior. It did not reopen, Play-test or deserialize the binary snapshots. A future comparison must use disposable copies with automatic sync disconnected. The [live script capture](evidence/assignment007-studio-edit-captures.json) preserves readable script state, not the complete unsaved scene, script-editor draft buffers or Play memory.

## 2. Scope and evidence

The supplied Assignment 007 attachment, project instructions, README, decision log, roadmap, Prototype 001 specification, Rojo configuration and latest visual/economy status reports were inspected. H, I and J materials remain historical evidence. [J remains BLOCKED](ASSIGNMENT_006_1R_J_INTEGRATION_READINESS.md), including adapter, receipts and lifecycle compatibility. Consolidation does not complete the accounting repair.

The initial read-only Git audit preceded all modifications. The baseline was then captured before creating recovery copies, ignore rules, tools or report content.

| Evidence | Contents |
| --- | --- |
| [Initial baseline](evidence/assignment007-baseline.json) | Initial file metadata and SHA-256, original Git status, HEAD, config and index checksums |
| [Complete inventory](evidence/assignment007-inventory.csv) | All 467 initial files with paths, sizes, UTC times, purpose, assignment, reference assessment and recommended action |
| [Place inventory](evidence/assignment007-places.md) | All 52 initial places and four locks, with size, UTC time, role and disposition |
| [Place CSV](evidence/assignment007-places.csv) | Full place hashes, assignment association and reference evidence |
| [Duplicate groups](evidence/assignment007-duplicates.json) | Every byte-identical group and theoretical redundant bytes |
| [Git audit](evidence/assignment007-git-audit.json) | Repository identity, refs, remote query, tracked contents, health and LFS checks |
| [Live Edit captures](evidence/assignment007-studio-edit-captures.json) | Source and class inventory from the two explicitly selected Edit DataModels |
| [Script comparison](evidence/assignment007-script-comparison.json) | Per-script normalized hashes and root/isolated comparisons |
| [Preservation manifest](../backups/assignment007-20261229/preservation-manifest.json) | Both copied economy files, original paths, timestamps and verified hashes |
| [Verification](evidence/assignment007-verification.json) | Every preserved-file comparison, ignore tests, JSON checks and Git integrity result |
| [Final storage](evidence/assignment007-storage.json) | Measured logical file totals and new-file inventory |

External coverage includes every file recursively under the eleven project-named Temp directories listed in the baseline, selected loose project-prefixed Temp files and the complete Studio AutoSaves directory including Archived. The Temp directory groups are Dreamyard005, Dreamyard-0052, Dreamyard-Economy, FD006MergeChecks, SAN-006, three SAN-0061H builds, two SAN-0061I builds and one SAN-0061J build.

A broader recursive scan of the whole system Temp tree was cancelled after it did not complete promptly. The completed project-specific inventory supplies the external counts. This report makes no completeness claim for unrelated or arbitrarily renamed files elsewhere on the machine, Roblox asset caches or other repositories. No operating-system cache cleanup was attempted.

Text-reference counts search the initially inventoried project documentation, code and configuration. They are discovery aids. They do not establish whether a saved Studio scene, Blender file, importer or unsaved session depends on a particular file. The inventory explicitly preserves that uncertainty. Root `default.project.json` maps the ten production Lua files and does not map saved places or authored art.

## 3. Git and GitHub state

| Check | Observed result |
| --- | --- |
| Repository root | `C:\Users\Habib\STEAL-A-NIGHTMARE` with an existing local `.git` directory |
| Branch | `main`, with no upstream configured |
| HEAD | `59ddbdede46fe4ea728843e1444552bf420d556e` |
| History | One reachable local commit, “Document Prototype 001 design review and prepare scoped Rojo project” |
| Local and remote-tracking branches | Local `main` only |
| Origin fetch and push URL | `https://github.com/TsmHabib03/STEAL-A-NIGHTMARE.git` |
| Read-only remote query | `git ls-remote --symref origin` succeeded with exit 0 and no advertised refs |
| GitHub repository | [TsmHabib03/STEAL-A-NIGHTMARE](https://github.com/TsmHabib03/STEAL-A-NIGHTMARE), HTTP 200, public, not archived |
| GitHub metadata | Nominal default branch `main`, reported size 0, API pushed_at `2026-12-28T05:52:20Z`. No branch contents were advertised |
| Integrity | `git fsck --full` exited 0 with no reported errors |
| Tracked contents | 15 index entries, design/rules/docs, root Rojo JSON and three deleted `.gitkeep` placeholders |
| Initial working changes | Seven modified rules/docs and three deleted placeholders, plus extensive untracked work. All preserved |
| Staging | Empty before and after this assignment |
| Ignore rules | None initially. Added narrow Studio-lock, interpreter-cache, desktop-metadata and future disposable-output exclusions |
| Git attributes | No repository `.gitattributes` initially or added in this assignment |
| Git LFS | Version 3.7.1 installed, filter configuration available, zero tracked LFS files |

The remote connection exists and responded successfully. Remote-write permissions and LFS upload authorization were not exercised. A public repository requires an intentional review of source, rights, evidence and any personal information before a future authorized upload.

The local commit does not contain the playable project. All ten actual production Lua files, FULLMAP, the other places, asset source/export files, harnesses and assignment reports are currently untracked. No second repository was initialized. No fetch, branch creation/deletion, configuration rewrite, history rewrite, staging, commit or push was performed. HEAD, `.git/config` and `.git/index` match the captured checksums.

## 4. Authoritative project and place inventory

The complete inventory is included as the [56-row place appendix](evidence/assignment007-places.md) and [machine-readable table](evidence/assignment007-places.csv). Both include the external files. This summary enumerates every initial workspace place.

| Workspace-relative place | Bytes | Role | Action |
| --- | ---: | --- | --- |
| `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | 2,731,800 | Named playable baseline | Protect |
| `Forgotten-Dreamyard-006-Egg-Tucklet-Integration.rbxl` | 2,731,614 | 006 asset integration snapshot | Retain |
| `Forgotten-Dreamyard-005.1-Collision.rbxl` | 2,690,654 | Collision repair snapshot | Protect |
| `Forgotten-Dreamyard-005-Isolated.rbxl` | 2,690,273 | Environment integration snapshot | Retain |
| `Assignment006_2/Dreamyard-006_2-QA.rbxl` | 2,731,167 | Visual QA disk copy, separately open session | Protect, do not overwrite with divergent Edit |
| `Place1.rbxl` | 112,391 | Earlier gameplay state | Retain, no current-authority claim |
| `STEAL-A-NIGHTMARE-Prototype-001.rbxl` | 99,435 | Earlier graybox snapshot | Protect |
| `STEAL-A-NIGHTMARE-Prototype-002.1-Backup.rbxl` | 99,435 | Byte-identical graybox backup | Protect |
| `STEAL-A-NIGHTMARE-Prototype-003.1.rbxl` | 109,082 | Historical reliability snapshot | Protect |
| `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` | 109,712 | Historical fixture milestone | Protect |
| `STEAL-A-NIGHTMARE-Tucklet-v003-LocalImport-Test.rbxl` | 109,712 | Byte-identical to 003.1A on disk | Retain, recorded role differs from bytes |
| `STEAL-A-NIGHTMARE-Tucklet-v003-Test.rbxl` | 109,712 | Byte-identical to 003.1A on disk | Retain, recovery relationship unresolved |

No root place or folder was moved. Existing scripts and reports depend on those names. The two preservation copies added during this assignment are outside the initial 52-place inventory and are listed separately in the preservation manifest and final storage inventory.

The open Economy scene and QA Edit scene each contained 726 MeshParts at inspection. Neither is an empty baseplate. The archived `Template_95206881_AutoRecovery_0_20261228_140644.rbxl` remains of uncertain purpose. No other saved binary was classified as empty based on its name, size or hash. No empty disposable baseplate was conclusively established.

## 5. Cleanup proposal and disposition

The proposed inventory was presented before any potentially destructive operation. It proposed retaining all discovered copies, preserving the two Economy states outside temporary storage and excluding lifecycle/cache output from future Git tracking. No deletion command was executed.

| Candidate or group | Apparent opportunity | Final disposition and reason |
| --- | --- | --- |
| Prototype 001 and 002.1 backup | One redundant copy, 99,435 bytes | Both retained as protected milestone/recovery records |
| 003.1A and two Tucklet test places | Two redundant copies, 219,424 bytes | Retained, protected snapshot and unresolved import/test provenance |
| 005 place plus Final005 and ReviewCheck | Two redundant external copies, 5,380,546 bytes | Retained as integration/reopen recovery material |
| 005.1 place plus three external copies | Three redundant external copies, 8,071,962 bytes | Retained, collision snapshot and audit reproducibility |
| Four identical generated Source/check `.rbxlx` files | Three redundant copies, 137,853 bytes | Retained, prior source-composition evidence and external references unresolved |
| Tucklet atlases, FBX imports and `.fbm` folders | Byte duplicates | Retained, Blender/importer paths and approved-asset requirements |
| Nightmare Egg atlas, sidecar and exports | Byte duplicates | Retained, importer/material associations and historical source |
| H/I/J generated harnesses and supporting modules | Rebuildable-looking files | Retained, exact tested inputs, manifests and saved/reopened evidence |
| Economy saved file and auto-recovery | Distinct hashes | Both retained and copied into durable project-relative storage |
| FULLMAP and other `.lock` files | Potentially stale or active | Left untouched. A lock filename or disconnected MCP session does not prove deletion safety |
| Archived Template recovery | Unknown scene | Retained, no verified disposable or empty status |

Across all file types and both scopes there are 28 hash groups and 16,900,655 theoretical redundant bytes. This is an upper bound obtained by retaining one representative per group. It includes intentional source copies, protected assets and evidence. It is not approved, achievable cleanup savings. No byte is counted as actually recovered.

### Files removed

None. No existing directory was removed or renamed. Potential future cleanup requires resolving reference/recovery uncertainty for each candidate and rerunning the same inventory against that exact file. No further routine confirmation is needed merely to repeat the read-only audit.

## 6. Studio workspace audit

| Session | Studio ID or PID | Observed state | Recommendation |
| --- | --- | --- | --- |
| Economy working test | `6fa3d359-f44b-472f-854d-1fd34876e734`, PID 6816 | Temp economy file, Edit, unpublished | Keep open. Saved/recovery copies preserved, complete unsaved scene not exported |
| Visual QA | `8eab593d-3737-4809-93b9-a48c7bccca2d`, PID 28824 | `Assignment006_2/Dreamyard-006_2-QA.rbxl`, Play, unpublished. Edit read separately | Keep untouched until unsaved work is separately preserved and drift is resolved |
| Start-page window | `5568b531-233a-48b1-8c6a-1b0447157947`, PID 29040 by process-title inventory | No place open | Unnecessary for current work. May be closed through normal UI after confirming no tabs or dialogs require preservation |
| FULLMAP | No connected open session | Saved file exists with original hash | Main identity documented. No new Studio window opened |
| Rojo server | PID 10524 | `rojo serve default.project.json`, localhost port 34872 | Left running. Target connection and actual cause of source drift are unproven |

No active session was declared obsolete merely because its place is isolated. Previous J/Harness and Place1 Studio IDs were absent from the fresh inventory. No session was stopped, closed, saved, reopened or synced.

All ten mapped Economy Edit scripts and all ten mapped QA Edit scripts matched root source. CollectionService, CreatureModel, MockPersistence, ProfileService and NightmareClient differ from the isolated counterparts. Three other scripts per scene, outside root Rojo ownership, were captured for recovery and left untouched.

The source observation is consistent with the already documented drift, but does not establish that Rojo caused it. A running local server proves availability, not a particular Studio connection. Do not bulk-sync `Assignment006-Isolated`, because its persistence and presentation changes have different review status.

## 7. Final organization and Git policy

Existing folder ownership was preserved. A broad migration into `game/main`, `game/source` or `game/assets` would break existing links and mappings without adding verified safety.

```text
STEAL-A-NIGHTMARE/
  .git/                         existing history and origin, unchanged
  .gitignore                    new narrow local-output rules
  README.md                     current authority and recovery pointers
  AGENTS.md                     preserved project instructions
  default.project.json          unchanged root source mapping
  *.rbxl                        existing baseline and milestone paths retained
  src/{server,client,shared}/    unchanged production source owners
  assets/                       versioned approved art and provenance
  blender/                      authored scenes, scripts and required exports
  Assignment006-Isolated/       unintegrated proposals and historical evidence
  Assignment006_2/              visual QA place and evidence
  tests/                        regression harness source and import fixtures
  references/                   research and supporting evidence
  docs/                         reports, plans and decisions
    evidence/                   immutable prior evidence plus 007 audit outputs
  backups/assignment007-20261229/  two preserved Economy states and manifest
  tools/                        repeatable inventory and preservation checks
```

For Assignment 008 onward, reserve ignored `scratch/<assignment>-<unique-id>/` for generated place builds, temporary logs and caches. Use ignored `logs/` for disposable local tool output. These are naming/workflow conventions for future work, not a reclassification of existing assignment directories. Useful evidence must be copied into an explicit evidence location with its input manifest before the scratch directory is considered for deletion. Recovery snapshots belong in a named backup folder with origin and hashes. Existing `.blend1`, `.fbm`, FBX, PNG, rigging and animation material remain eligible for tracking and are not globally ignored.

### Tracking recommendations

- Track production Lua, root Rojo configuration, reviewed tooling, harness source, decisions, reports and evidence needed to reproduce results.
- Track the authoritative place with all required asset source and interchange dependencies. The source-only Rojo build cannot reconstruct the imported map and Studio-owned art.
- Preserve named protected snapshots and the two economy recovery states in the approved archive strategy. Recording a path in Git without storing the corresponding binary does not provide restoration.
- Review duplicate exports case by case. Keep `.fbm` texture paths until a clean import test proves they can be removed. Do not use blanket ignores for backup, isolated or test material.
- Keep Studio locks, interpreter caches, disposable logs and future scratch output out of Git. Current reports and asset dependencies remain visible to Git.

### Git LFS recommendation

Git LFS is installed and configured at the filter level, but no repository attributes select any paths. No existing file exceeds 6,250,955 bytes in the workspace baseline. LFS is useful primarily for future binary version growth and intentional asset retention here.

Before a future authorized binary checkpoint, review the repository's public visibility, storage/bandwidth allowances, rights and restoration requirements. A suitable scoped policy would select reviewed `.rbxl`, `.rbxlx`, `.blend`, `.fbx` and other approved binary source/animation formats. Assess whether large texture atlases also belong in LFS. Keep text code and human-readable audit evidence in normal Git. Apply a reviewed `.gitattributes` policy before first adding those untracked binaries. Check attributes and locally inspect resulting pointers before committing. No LFS migration or filter-policy change was executed during this assignment.

Existing history contains no large asset history requiring migration. Do not rewrite it. Git LFS pointers require the matching uploaded objects for another machine to restore a build. Installed filters and a successful read-only Git query do not prove the LFS upload path, quota or future clone restoration works.

Official GitHub references checked during the audit are [About Git LFS](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage) and [Configuring Git LFS](https://docs.github.com/en/repositories/working-with-files/managing-large-files/configuring-git-large-file-storage). No numeric quota was assumed.

### Restoration procedure

Today, restore from the local workspace and preservation manifest. Verify FULLMAP against the hash in section 9 and verify the desired economy snapshot against its own manifest. Open a disposable copy after checking sync isolation. Keep script selection, complete scene assets and working-state reconciliation explicit. MockPersistence supplies no durable player database.

Restoring only current Git HEAD yields design/configuration content and placeholder directories, with changed documents reverting to their historical commit state. The remote currently advertises no content to restore. A complete local filesystem backup remains important because these preservation copies share the same disk. This assignment neither created an off-device backup nor tested a clean clone or complete game reopen.

After a separately authorized reviewed checkpoint and push, a future recovery test should clone into a new directory, fetch all required LFS objects if enabled, verify hashes, open a disposable full-map copy, inspect approved asset templates, build code into scratch and run the approved regression matrix. Keep rollback files separate from outputs and require a reviewed promotion decision.

## 8. Storage measurement

Counts use logical file lengths, not allocated NTFS clusters. Workspace totals exclude `.git`. External totals cover only the 131 captured project/recovery files. Git object storage is separately reported by the audit and was not pruned. Runtime-created lock changes are outside deletion accounting.

<!-- STORAGE_START -->
| Scope | Before files | Before bytes | After files | After bytes |
| --- | ---: | ---: | ---: | ---: |
| Workspace excluding .git | 336 | 186177724 | 357 | 192637079 |
| External captured cohort | 131 | 43105079 | 131 | 43105079 |
| Combined | 467 | 229282803 | 488 | 235742158 |

Measured at 2026-12-29T07:27:04.1533089Z. Workspace growth is 6459355 bytes. Removed files 0. Deletion savings 0 bytes.
<!-- STORAGE_END -->

Two binary preservation copies add exactly 5,465,770 bytes. Additional growth comes from source captures, inventories, verification evidence, tools and documentation. The final storage JSON lists added files so that preservation growth cannot be mistaken for cleanup savings. New files are deliberately excluded from the immutable initial inventory and listed in the final inventory instead.

## 9. SHA-256 and validation

| Protected file or recovery state | SHA-256 |
| --- | --- |
| Production `src/server/ProfileService.lua` | `A94DD5F738C7456ED63F18A08D9FCDBC5434B96AA70752980112D129ECE7F015` |
| FULLMAP | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| Collision snapshot | `7B9782AF4EDC4A8420FAA95EF001741A158847AA8CCD9055ECDCC71BCD11159E` |
| Egg integration snapshot | `7D9D1F1FE7ABECC092BADE90F571C53FA16CC3CE33DEB5F0C99BDF19895E9E25` |
| Visual QA saved place | `4190F8C0FE47D2AA98F78B235F7CDA9DE123DB5612034C98D22805E905687666` |
| Owner-identified Economy saved place and copy | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| Economy auto-recovery and copy | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |

Every other inventoried hash remains available in the baseline and verification evidence, including approved Tucklet v003 and Egg v001 source scenes, FBX, atlases and both isolated ProfileService proposals.

Executed checks are reproducible from the repository root with PowerShell 7.

```powershell
& ./tools/Export-ProjectInventory.ps1
& ./tools/Test-ProjectConsolidation.ps1
git fsck --full
git diff --check
git ls-remote --symref origin
```

The exporter reads the captured baseline and refreshes only the 007 inventory views. It does not recapture historical state or delete files. The test tool rechecks hashes and the Git/ignore contract. It writes only its named 007 verification output. Do not rerun it expecting unchanged hashes after a later authorized implementation.

| Check | Result |
| --- | --- |
| Inventory export and required fields | PASS, 467 rows, ISO UTC modification times preserved |
| Original workspace preservation | PASS, 332 hashes unchanged, two authorized documentation edits |
| External preservation | PASS, 129 hashes unchanged, two locks excluded |
| Other workspace locks | Two excluded, no lifecycle-file mutation attempted |
| Recovery copies | PASS, 2 of 2 verified against source before and after copying |
| Git HEAD/config/index/staging | PASS, unchanged and nothing staged |
| Ignore rules | PASS, 12 cases cover preserved inputs and ignored local output |
| Git object health | PASS, fsck exit 0 |
| Whitespace check | PASS, exit 0. Existing Git CRLF-conversion warnings were informational |
| Audit JSON | PASS, parsed including Studio class-map keys through hashtable decoding |
| Local documentation links | Checked before completion, evidence retained in validation output |
| Gameplay, multi-client, income, durable persistence and clean restore | Not run, outside consolidation scope |

The inventory exporter and verifier were exercised and corrected before their final passing runs. A locked Studio lifecycle file was intentionally excluded after a read-sharing failure. No locked place was force-opened and no Studio state was changed to bypass the lock. Official [Instance documentation](https://create.roblox.com/docs/reference/engine/classes/Instance) was consulted for the read-only hierarchy inventory. The Roblox documentation-lookup skill was used.

## 10. Remaining risks and Assignment 008 workflow

1. Resolve the saved Economy, newer auto-recovery and root-matching live Edit states in disposable copies. Inspect scene and script differences and run the intended behavior checks. Never overwrite the preserved originals. This audit did not establish which snapshot contains every desired change from last night.
2. Keep FULLMAP's identity stable while the two separate tracks are reviewed. Visual repair and economy recovery remain unpromoted. J's accounting integration blockers are unchanged.
3. Determine the actual target of any automatic Rojo connection before editing or opening recovery copies. Use a dedicated, narrowly mapped test configuration. Do not bulk-sync unfinished isolated persistence into a visual QA place.
4. For each future assignment, record input place hash, code hashes, Studio ID, storage boundary and expected output before testing. Build in a unique scratch directory. Keep explicit bounded test controls and evidence outside production source.
5. Preserve test output and exact build manifests in a named evidence directory. Retain every state required to reproduce a failure or recover user work. Only classify generated output as disposable after checking references and completing recovery preservation.
6. Prepare a reviewed source/binary tracking list and LFS policy. Commit and push only after separate explicit authorization. Current GitHub visibility is public, so review contents before any upload. No remote write was attempted to establish permissions.
7. Prove a fresh-directory restore after a future authorized complete checkpoint. Until then, keep a complete filesystem backup of source, baseline, asset dependencies, evidence and recovery states. Same-disk preservation does not protect against disk loss.
8. A single main development Studio target can be selected once unsaved state and drift have been resolved. The current Economy and QA windows were left open to preserve ongoing work. Close the empty start window if no UI needs preservation, then retire additional test sessions only after their results and required scene state are safely captured.

### Actions requiring future scope or authority

Production promotion, economy integration, resolving live visual behavior, Studio saves or session shutdown with unsaved work, commits, pushes, LFS uploads, experience publication and deletion of uncertain/protected material were not performed. The next bounded technical task is a sync-isolated comparison of the preserved economy states against live/root and isolated source, followed by targeted verification. That is distinct from the completed consolidation audit.
