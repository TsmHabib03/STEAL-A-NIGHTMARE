# Assignment 006.10 — Approved Tucklet Idle Integration & Runtime Verification

## Integration verdict

**PASS for automatic local Roblox Studio integration.** The exact approved Candidate01 starts automatically on a normally hatched and placed Tucklet, produces measured bone movement, loops, suppresses duplicate initialization and releases its track on removal. Ordinary hatch, placement, alignment and continuing income pass the local regression.

**Hosted playback remains BLOCKED by the absence of an authorized published animation asset.** This assignment prohibits uploads and publication. The integrated local source uses Roblox's documented Studio-only clip registration path. It does not turn its temporary hash into a deployable asset ID. No hosted-playback, persistence-readiness or full-game release certification is made.

## Approval and starting checkpoint

The Assignment 006.10 request explicitly approves Candidate01 and records the owner's feedback.

> Its good a small animation of breathing to make it lively creature.

The accepted intent is subtle breathing. No motion redesign, stronger inflation, new candidate or procedural breathing was introduced.

Before editing, branch `main`, local HEAD and GitHub `origin/main` all matched `e28929f5425b0a167b647d0e7030b18d5b90ba47`. The [pre-change baseline](evidence/assignment00610-baseline.json) records all 611 tracked files and 16 concurrent untracked file hashes. The previously modified QA place was also hashed in its existing working-tree state.

The [006.9 review](ASSIGNMENT_006_9_TUCKLET_CANDIDATE_REVIEW_PACKAGE.md) remains a historical record. Its pending approval is superseded by this request. Its original unapplied three-file proposal remains preserved.

## Approved inputs

| Role | Preserved file |
| --- | --- |
| Approved original Tucklet source and action | [`NM001_Tucklet_v003.blend`](../blender/models/NM001_Tucklet_v003.blend) |
| Original interchange export | [`NM001_Tucklet_v003.fbx`](../blender/exports/NM001_Tucklet_v003.fbx) |
| Approved Candidate01 source | [`NM001_Tucklet_Breathing_TR_0068_Candidate01.blend`](../blender/models/candidates/NM001_Tucklet_Breathing_TR_0068_Candidate01.blend) |
| Approved Candidate01 export | [`NM001_Tucklet_Breathing_TR_0068_Candidate01.fbx`](../blender/exports/candidates/NM001_Tucklet_Breathing_TR_0068_Candidate01.fbx) |
| Evaluated motion data | [`Candidate01 JSON`](../assets/animations/NM001_Tucklet_Breathing_TR_0068_Candidate01/NM001_Tucklet_Breathing_TR_0068_Candidate01.json) |
| Exact integrated clip | [`Candidate01 KeyframeSequence`](../assets/animations/NM001_Tucklet_Breathing_TR_0068_Candidate01/NM001_Tucklet_Breathing_TR_0068_Candidate01.rbxmx) |

Every input above remains byte-identical. The unchanged sequence has 97 frames, 485 poses and a four-second duration. Only Puff has authored movement. The rig, mesh, weights, UVs, texture and original animation remain preserved. The unchanged Nightmare Egg source, exports and textures are included in the baseline checks.

The candidate's encoded translations already compensate for the model's canonical scale of approximately `0.01`. Integration reuses those encoded values. It does not change the model scale or compensate a second time. All 485 Studio poses decode to the existing desired offsets with maximum component error `2.881e-8`. Rojo's source-build serialization preserves the encoded poses within `3.407e-7`.

## Production changes

| File | Change |
| --- | --- |
| [`src/server/CreatureAnimationConfig.lua`](../src/server/CreatureAnimationConfig.lua) | Selects the approved local clip name, expected scale/duration, bounded startup deadline and fade. Keeps the published asset ID empty because upload is prohibited |
| [`src/server/CreatureAnimationService.lua`](../src/server/CreatureAnimationService.lua) | Owns presentation loading, Animator reuse, local Studio registration, priority, looping, phase, duplicate suppression, failure status and cleanup |
| [`src/server/CollectionService.lua`](../src/server/CollectionService.lua) | Imports the presentation service, starts it after a display enters Workspace and stops it before display destruction |
| [`default.project.json`](../default.project.json) | Maps the existing approved XML to `ServerStorage.NightmareAnimations.TuckletIdleCandidate01` while preserving unknown instances |

`CreatureModel.lua` is unchanged. The imported template already contains its AnimationController and Animator. The new service reuses these and creates a controller or Animator only if missing. No geometry, template, hatch rules, placements, prices, income calculation, profile mutation, adapter or persistence implementation changed.

The CollectionService diff is checked mechanically against the starting commit. Its only changes are the presentation import and the two lifetime hooks. A source-only Rojo build contains the scripts and clip. It does not recreate the full environment or imported mesh and must not replace FULLMAP.

## Startup and lifetime

1. The existing display construction clones the approved template and retains its bottom-center pedestal alignment.
2. After the model enters Workspace, the presentation service validates NM001, its canonical scale and all five expected bones. It reserves one service entry for that model before scheduling work.
3. Asset registration and loading run in a deferred task. They do not yield inside display construction, a profile mutation, a hatch transaction or an income operation.
4. Inside Studio, the existing mapped sequence is registered once and the resulting local hash is cached for subsequent displays. Outside Studio, the service requires a configured published ID. An unavailable source emits a warning and sets an explicit failed presentation state.
5. The loaded track uses `Enum.AnimationPriority.Idle`, looping and speed 1. Its loaded duration must be four seconds. A scheduled Start result alone is never treated as proof of motion.
6. A stable hash of the existing creature ID chooses a phase within the same four-second clip. This implements the art direction's staggered starts. It changes neither keyframes nor playback speed. The phase remains stable across display rebuilds.
7. Repeated Start calls on the same live service entry reuse its initialization. Twenty such calls preserve the original single track in the actual gameplay service context.
8. Explicit removal, destruction or leaving Workspace stops and destroys the owned track, destroys its Animation, disconnects listeners, cancels the deadline and releases the entry. A load completing after removal or timeout discards its track through entry-identity checking.

Diagnostic attributes expose `Loading`, `Playing`, `Failed` or `Stopped`, the local/published source, startup duration and phase. Failures remain visible in Output and attributes. A stopped display does not claim successful playback. No replacement animation or economic fallback is introduced.

## Timing decisions

The proposed five-second deadline and 0.15-second fade were retained after local tests.

| Measurement | Observed evidence |
| --- | --- |
| Final normal spawn startup | `0.016357` seconds |
| Final six additional spawn startups | `0.000177`–`0.000371` seconds |
| Independent preceding passing session | Cold startup `0.017169` seconds |
| Final placement request | `0.053587` seconds, including the normal gameplay RemoteFunction |
| Fade weight | Increased monotonically from approximately `0.111` at the first sample to 1 by `0.150106` seconds after that sample |
| Actual five-second deadline test | Failed at `5.009132` seconds, injected late load returned by `5.224570` seconds, zero tracks retained |

The five-second value is an engineering bound on accepting a local startup. It leaves substantial margin over measured local loading and prevents indefinite ownership by an incomplete load. It cannot cancel the engine's underlying request. Both the deadline and a completion-time check reject late results. The [separate deadline test](evidence/assignment00610-deadline.json) preserves the real production timeout and adds a 5.2-second delay only in an isolated test service clone.

The 0.15-second fade provides a gradual weight transition into a staggered phase. Its numerical transition passed. Blank viewport capture prevents a new visual smoothness claim. Neither timing value has been validated against an uploaded asset, hosted server, slow network or mobile device.

The stable phase policy is an implementation choice made to satisfy the existing staggered-start art direction. The six test IDs span phases from `0.153294` to `3.207949` seconds. No user approval of a redesigned motion was needed or inferred.

## Actual Play evidence

Tests reused the existing disposable FULLMAP copy at `scratch/assignment0068-a240175a7bdf46adae96faf67fbb42ee/Tucklet-0068-Disposable.rbxl`. It was inspected before scoped source installation. Embedded CollectionService and CreatureModel matched the starting root source. The place has zero PlaceId and GameId, with Mock persistence selected. No new baseplate, independent project or place replacement was created.

The [final runtime evidence](evidence/assignment00610-runtime.json) records a fresh Play session through the ordinary hatch and placement RemoteFunction. The test Script then uses the same service instance as gameplay. The client observer reads actual Animator-produced transforms without writing bone values.

| Check | Final result |
| --- | --- |
| Initial profile | 100 coins, no creatures, no placements |
| Starter hatch | Successful, one bound NM001, 100-coin debit, balance 0 |
| Placement | Successful on pedestal 1, income rate 1 |
| Automatic track | Four seconds, playing, looping, Idle priority |
| Client track count during observation | Minimum 1, maximum 1 |
| Samples | 496 over `8.278732` seconds |
| Loop wraps | 3 within the 14-second bound |
| Puff maximum change from initial sampled pose | `0.05959709` transform-component units |
| Root, Corner_L, Corner_R and Carry movement | Exactly zero measured change |
| Model pivot drift | Exactly zero measured change |
| Loop seam Puff vertical offsets | Approximately `1.582e-5` studs at each observed wrap |
| Maximum client component error against the approved sampled curve | `7.8591e-5` |
| Repeated-phase comparison | Two closely matching phase pairs, maximum component difference `9.314e-8` |
| Pedestal bottom gap | 0 studs |
| Rest mesh bounds | Approximately `4.98 × 3.01 × 3.406788` studs |
| Continuing income | Balance increased to 30 at the recorded snapshot, rate remained 1 |
| Replayed starter receipt | Same state and balance, no extra creature or debit |
| Remaining test models before stopping | None |

The transform comparisons, fixed lower bones, repeated seams and unchanged pivot provide numerical evidence against accumulated pose or position drift over the measured loops. They do not measure skinned-vertex clipping or long-duration device performance.

## Lifecycle and failure regression

All 28 cases passed in two independent fresh Play sessions. The [preceding passing session](evidence/assignment00610-repeat-runtime.json) and final runtime file retain every result. Expected injected failures produce explicit warnings. No unexpected test timeout occurred in either passing run.

| Case | Result |
| --- | --- |
| Twenty repeated starts preserve the original track | PASS |
| Automatic four-second looping Idle playback | PASS |
| Repeated spawn 1 | PASS |
| Despawn releases track 1 | PASS |
| Repeated spawn 2 | PASS |
| Despawn releases track 2 | PASS |
| Reparent restarts one active track 2 | PASS |
| Repeated spawn 3 | PASS |
| Despawn releases track 3 | PASS |
| Repeated spawn 4 | PASS |
| Despawn releases track 4 | PASS |
| Reparent restarts one active track 4 | PASS |
| Repeated spawn 5 | PASS |
| Despawn releases track 5 | PASS |
| Repeated spawn 6 | PASS |
| Despawn releases track 6 | PASS |
| Reparent restarts one active track 6 | PASS |
| Stable creature IDs stagger playback | PASS |
| Stop before deferred load owns no track | PASS |
| Repeated Stop is safe | PASS |
| Missing bone fails safely | PASS |
| Wrong canonical scale fails safely | PASS |
| Missing clip fails without blocking gameplay | PASS |
| Subsequent spawn recovers after missing clip | PASS |
| Original display survives unrelated failures | PASS |
| Injected failure cleanup InvalidReference | PASS |
| Injected failure cleanup LoadException | PASS |
| Injected failure cleanup LateLoad | PASS |

All failure controls live in `tests/tucklet-integration` and disposable test modules. Production source contains no injected delay, forced error, test toggle or RemoteFunction for animation control.

### Investigation corrections

Early diagnostic runs are preserved rather than presented as passing results.

- Calling `require` through the Studio execution tool used a separate module context from the running game. Calling Start there could create a second server track. The final duplicate checks run in an ordinary server Script sharing the gameplay service instance. They pass without a second track.
- An unparented or destroyed Animator can return a frozen list containing a stopped track. Early cleanup assertions treated that retained query result as active playback. The [diagnostic](evidence/assignment00610-cleanup-diagnostic.json) records `IsPlaying = false` and stopped state. The final checks verify zero tracks while the explicitly stopped display remains in Workspace, and successful single-track restart after reparenting.
- One early placement request encountered the existing gameplay cooldown. The final procedure uses the configured cooldown before submitting placement. No gameplay rate limit changed.
- A tooling outage temporarily made Studio and workspace commands unresponsive. After access recovered, the previous Studio connections were unavailable. The existing disposable file was reopened and the probes were rerun successfully. The outage is not attributed to animation logic, and no unretrieved probe result is counted.

## Reproducible procedure and verification

The [test README](../tests/tucklet-integration/README.md) provides exact Edit installation, fresh Play gameplay, client observation, server continuation barrier, failure checks, deadline test and manual viewport inspection steps. Installation copies only inspected presentation paths and the existing encoded clip. It leaves persistence and Studio-owned scene assets intact.

```powershell
python tests/tucklet-integration/VerifyIntegration.py
$env:PYTHONPATH=(Resolve-Path 'scratch/assignment0071/python').Path
python -m unittest discover -s tools -p 'test_inspect_rbxl.py' -v
rojo build default.project.json --output scratch/assignment00610-08fe405e454141e2bc6266fb14800187/source-build.rbxl
git diff --check
```

| Additional validation | Result |
| --- | --- |
| Read-only integration verifier | Passed, saved in [verification JSON](evidence/assignment00610-verification.json) |
| Existing RBXL inspector tests | 6 passed |
| Rojo binary and XML source builds | Passed, XML contains the mapped 97-frame sequence |
| Root and tested Studio source | All four inspected presentation-related source files match |
| Python test tooling syntax | Passed |
| Configured Gitleaks scan | No leaks found |
| Whitespace and scoped diff | Passed |

Historical 006.8 and 006.9 evidence and verifiers remain unchanged. Their assertions deliberately enforce an unintegrated historical source state, so they are not current integration acceptance checks.

Official API references were checked for [non-humanoid playback](https://create.roblox.com/docs/animation/using), [Animator loading and replication](https://create.roblox.com/docs/reference/engine/classes/Animator), [local clip registration](https://create.roblox.com/docs/reference/engine/classes/AnimationClipProvider) and [track fading](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack). Non-character tracks start on the server. Local registration is expressly documented as Studio-only.

## Integrity and delivery

All 607 tracked baseline files outside the four intentionally edited existing files retain their original bytes. This includes the pre-existing modified QA place, every asset and candidate file, FULLMAP, protected backups, historical reports and all persistence source. All 16 concurrent untracked file hashes remain unchanged.

| Protected file | SHA-256 |
| --- | --- |
| `Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl` | `2583EBB5E967A75D8877EC19FC21B7D3DB8AF365549B18C866626A205524918B` |
| `blender/exports/NM001_Tucklet_v003.fbx` | `4F9B5195281E3BECD6DA49B367D87E4EE41B2D050BE9D11C3BB8B652CAE057C9` |
| `blender/exports/Nightmare_Egg_v001.fbx` | `4D7F53E863F7C3D8686893E8150B0C7270A17A4BE9EDC7080E04B862E80201C7` |
| `blender/models/NM001_Tucklet_v003.blend` | `E1403DB8AA9D81BE546354AD9811719024DAB59879335FC1C57E6A2847E6320F` |
| `blender/models/Nightmare_Egg_v001.blend` | `FD3A05785CB4E5D549B06CC99CC3EFA4ECC77A5A6F24018EFE0328733750040E` |
| `backups/assignment007-20261229/Economy-0061-Isolated.rbxl` | `29DEC9209DF6D0E3A80484D94E22901C743D3F6C8CB07EEB799EF309DCB105DC` |
| `backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl` | `111AE49FBAF7588C427FF7E4B8B3B232738AA1430C505997391A247E23665919` |
| `blender/exports/candidates/NM001_Tucklet_Breathing_TR_0068_Candidate01.fbx` | `A96B216A1A4573BCA503ACCE928826FD98F7E15A378D435B96F1E467E0CF79B7` |
| `blender/models/candidates/NM001_Tucklet_Breathing_TR_0068_Candidate01.blend` | `42C937563F68729782E036F9F0E52D6CFE01670D47AC1D533A874E19668190B6` |

Only the new presentation files, scoped mapping/hooks, test tooling/evidence and status documentation belong in this assignment's commit. The QA modification, visual audit, enhancement design and `docs/evidence/assignment007` remain excluded. The artifact manifest records the assignment files. The final chat response records the ordinary commit/push and matching local/remote HEAD after delivery.

No Studio place save, Roblox upload, publication, live DataStore activation, history rewrite, force-push, protected backup deletion or FULLMAP replacement occurred. Studio is stopped in Edit, with marked lifecycle and deadline test controls removed. The disposable working copy retains its unsaved presentation integration for inspection.

## Limitations and rollback

- The [final capture](evidence/assignment00610-play-blank.jpg) contains the HUD over a blank world. User design approval remains accepted. This report supplies numerical runtime evidence and a manual inspection procedure without asserting a new visual pass.
- Automatic local Studio playback is verified. A hosted environment will report failed presentation until a separately authorized, ownership/access-verified published Candidate01 ID is configured. No such upload was attempted.
- Multiplayer, late join, reconnect, mobile, long-duration memory and full-display-count performance are untested here. A local server/client session does not certify hosted animation replication.
- No standalone Luau type-analysis pass was run. Actual Studio loading and execution passed for the integrated code.
- Economy and persistence implementation remain unchanged and retain their prior independent limitations.

For a scoped code rollback, restore the presentation mapping and hooks with an ordinary new commit, stop the owned tracks and remove the two presentation modules if no longer referenced. Preserve the approved clip, mesh, source assets, FULLMAP and profile data. Clearing a future published ID alone returns to local Studio registration, so it must not be described as a global animation-disable switch. A hosted rollback with no published ID reports unavailable presentation while gameplay remains operational.

**Assignment acceptance is PASS for the requested local Studio integration. Hosted deployment and the game's wider production readiness remain outside this acceptance.**
