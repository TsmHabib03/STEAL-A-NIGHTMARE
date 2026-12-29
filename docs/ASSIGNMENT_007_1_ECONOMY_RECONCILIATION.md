# Assignment 007.1 economy recovery reconciliation

29 December 2026. **No verified canonical economy repair selected. Both recovery files retained unchanged.**

## Compared inputs

| State | Project-relative path | SHA-256 |
| --- | --- | --- |
| Owner-identified saved Economy | `backups/assignment007-20261229/Economy-0061-Isolated.rbxl` | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| Newer auto-recovery | `backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl` | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |
| Named main baseline | `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |

Also inspected current root source, `Assignment006-Isolated/src`, the separate I candidate, and the complete H, I and J reports. The report and test results remain historical and were not relabeled as current runtime validation.

## Method and coverage

The comparison was performed offline without opening or changing a Studio place. The [read-only inspector](../tools/inspect_rbxl.py) validates binary framing, decompressed sizes, class/instance counts and parent references. It extracts script text and compares the complete bytes of every serialized property column. No embedded script is executed and no modified place is written.

Both Economy snapshots contain 2,921 instances and 13 scripts. Their referent IDs, class names, instance names and parent relationships agree exactly. Of 1,932 serialized property columns, exactly five differ.

| Class and property | Meaning established by inspection |
| --- | --- |
| `ModuleScript.Source` | Four ModuleScript source changes listed below |
| `LocalScript.Source` | One client script source change listed below |
| `Camera.CFrame` | Saved camera transform differs |
| `Camera.Focus` | Saved camera focus differs |
| `Instance.UniqueId` | Four serialized Instance IDs differ. Their application meaning was not inferred |

Every other property column matches byte-for-byte for these two snapshots. This includes geometry, asset references, rig/bone properties, animations and lighting arrays. This is a serialized-data comparison, with no claim about current Roblox rendering or gameplay. The script comparison ignores CRLF/LF differences and trailing final newlines when associating a saved script with a source file. Exact extracted source hashes are retained as well.

Lune 0.11.2 could not fully deserialize these modern files because `Content` type 3 is unsupported. The fallback inspector leaves unneeded property types opaque and hashes them in full. Its six synthetic tests cover uncompressed/LZ4/Zstandard input, XML input, missing Source rejection and truncation rejection. It does not claim a full engine-equivalent decoder. All 52 original inventory places were successfully inspected with this bounded method.

See [comparison evidence](evidence/assignment0071-economy-comparison.json) and the [complete five-script diff](evidence/assignment0071-economy-recovery.diff).

## Script changes and retained work

| Embedded script | Owner-identified saved Economy | Newer auto-recovery |
| --- | --- | --- |
| `ProfileService` | Earlier isolated snapshot-based accounting proposal, matching H subject source aside from final newline | Root service with debit/income delta defect and old Flush rollback |
| `MockPersistence` | Isolated test controls for reset, delayed yield, release, forced failure and ambiguous result | Root adapter without those extra controls |
| `CreatureModel` | Clones the approved v003 creature template | Root block-placeholder factory |
| `CollectionService` | Isolated approved-mesh pedestal alignment path | Root placeholder display path |
| `NightmareClient` | Isolated approved egg ViewportFrame preview and row handling | Root text-only hatch button |

The other eight scripts match between the Economy snapshots. The ten root-mapped scripts in auto-recovery match current root source after newline normalization. The saved Economy matches the earlier isolated source set. Neither contains the separate I recovery implementation.

The newer auto-recovery therefore lacks isolated work present in the owner-identified saved file. It does not supply a newer verified transaction repair. Its camera and identity differences have no demonstrated economy correctness benefit. The sequence is consistent with the previously observed live/root script divergence, while the event that caused the replacement remains unproven.

### Main FULLMAP finding

Offline inspection shows that the existing FULLMAP already embeds the earlier isolated presentation code, earlier snapshot-accounting proposal and instrumented mock controls. It contains 2,918 instances and 13 scripts. Its mapped sources match the saved Economy's isolated set after newline normalization. It is not byte-identical to the Economy scene, which also has three additional network/container instances. Main-file property arrays were not treated as interchangeable with the Economy arrays.

This finding qualifies the phrase “authoritative playable baseline”. FULLMAP is the named scene/recovery baseline. It is not a verified economy release and does not match all root source. Tracking it unchanged records the existing state. It does not integrate I or approve its older embedded accounting code. Do not sync root or isolated source over it merely to make the copies agree.

## Implemented changes and unresolved defects

- H established independent barriers and reproduced queue/reset stalls. Its 21-case final suite had 19 passes, two ambiguous-after-success failures and no unexpected timeouts.
- The saved Economy contains the earlier isolated snapshot proposal and the old mock controls. It retains the proposal's asymmetric Writer comparison, exception-related queue risks and failed-Flush income discard semantics. The broken legacy reset/yield controls are preserved historical material.
- I's separate candidate uses counter-based income snapshots, protected queue cleanup, pending reconciliation and structured receipts. Its 50 deterministic cases passed twice in its documented isolated composition.
- J remains BLOCKED. Native adapter envelope, release retry, fencing generation, shutdown/load race, legacy receipts, post-release mock behavior, metadata preservation and lifecycle ownership gaps prevent integration readiness. The receipt retention policy and real backend behavior remain unresolved.
- Production root still contains the known accounting defect. Neither a later timestamp nor the saved presentation improvements close the transaction-safety gate.

## Reconciliation decision

Keep the saved Economy as the owner's identified recovery reference for the isolated changes. Keep the newer auto-recovery as a separate recorded state. Preserve FULLMAP unchanged as the named scene baseline. Preserve root source and I as distinct reviewed inputs with their existing limitations.

No merge, replacement, Studio save, root edit, sync, DataStore activation or accounting repair was performed. No completed economy repair is claimed. A future authorized repair should first resolve J's isolated compatibility blockers and then run the actual caller/gameplay matrix before selecting and promoting a canonical economy implementation.
