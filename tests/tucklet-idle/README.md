# Tucklet idle diagnostics

Assignment 006.7 diagnostics inspect approved animation without changing its source or inventing motion. The [runtime report](../../docs/ASSIGNMENT_006_7_TUCKLET_IDLE_ANIMATION_RUNTIME_REPORT.md) records a **BLOCKED** animation verdict.

## Read-only source inspection

Run from the repository root with Blender 5.3.1 installed. The script opens the approved blend and imports the existing FBX into a separate empty Blender scene. It never saves either asset.

```powershell
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' `
  --background --factory-startup `
  --python tests/tucklet-idle/InspectDeformation.py -- `
  --root (Get-Location).Path `
  --output (Join-Path (Get-Location).Path 'docs/evidence/assignment0067-deformation.json')
```

Each input's actual action range is evaluated over 97 frames. The FBX reimport starts at frame 2 and ends at 98. Samples retain their input frame numbers. Distances and rigid-fit errors use evaluated mesh coordinates in that input's world units. The fit is diagnostic only. No fitted motion is exported.

## Disposable FULLMAP runtime procedure

1. Copy the authoritative FULLMAP into a fresh ignored scratch directory. Compare SHA-256 values before opening. Select an unused Studio window and open that copy. Keep other Studio places untouched. Do not sync Rojo or save the test place.
2. Inspect embedded `StorageConfig`. Require the existing Mock adapter and confirm the local test has PlaceId and GameId zero. Preserve API settings.
3. Start one-client Play. On Client, invoke `ReplicatedStorage.NightmareRemotes.Request` with `GetState`, then `HatchStarter` and a unique `OperationId`. Use the normal initial 100 coins. Do not inject currency. Allow the existing request rate limit between calls.
4. Move the disposable test character to its assigned plot using the Server. Invoke `Place` from Client with the hatched creature's ID and slot 1. Confirm one bound NM001, zero coins immediately after placement and rate 1.
5. Evaluate [RuntimeProbe.lua](RuntimeProbe.lua) as a function body on Server. Keep its returned table in `shared.Assignment0067Probe`. Select the workspace model named `Displayed_` followed by the returned creature ID. Pass that model and `ServerStorage.RBX_ANIMSAVES.NM001_Tucklet_v003["NM001_Tucklet_v003.001"]` to `start`.
6. Poll until the probe completes. Sampling ends after two clip lengths plus 0.25 seconds, with a ten-second sampling limit. An external caller should impose an eleven-second polling deadline and a fifteen-second tool timeout. Record `poll()` before calling `stop()`. `stop()` removes only the probe's track and Animation.
7. During Play, clone the unchanged saved sequence to ReplicatedStorage as `Assignment0067_SavedSequence`. After the Server diagnostic track has been stopped, repeat the probe on Client using the replicated display and that sequence. Use a fresh probe table. Confirm `OriginalTracks` is empty for independent runs. Delete the temporary sequence after both runs.
8. Test `validate` with missing model, missing Animator, missing sequence, wrong reference class and valid references. Use an empty temporary workspace Model for the missing-Animator case, then destroy it. These checks protect the diagnostic. They do not implement production fallback handling.
9. Capture client viewport output. A blank capture cannot verify appearance or movement. Record actual Bone.Transform and TransformedWorldCFrame deltas. Confirm the display bounds, pedestal gap, one creature, placement, continuing income and diagnostic cleanup. Inspect Output.
10. Stop Play without saving. Verify protected and disposable place hashes. Do not upload an animation or activate DataStore.

Example bounded polling after loading the probe into `shared` follows.

```lua
local probe = shared.Assignment0067Probe
local deadline = os.clock() + 11
while probe.Status == "Running" and os.clock() < deadline do
    task.wait(0.1)
end
local result = probe.poll()
assert(result.Status ~= "Running", "Diagnostic deadline exceeded")
probe.stop()
return game.HttpService:JSONEncode(result)
```

`TimeWraps` counts sampled animation-time wraps. `DidLoopEvents` is frozen when sampling ends. AnimationTrack fields are captured at sampling completion. Successful load and looping do not imply a moving skeleton.

## Evidence and preservation checks

```powershell
python tests/tucklet-idle/VerifyEvidence.py
```

This is read-only by default. The thirteen audit assertions check recorded observations, documentation and every baseline file. They deliberately require the observed zero-movement failure. They are not thirteen animation acceptance passes. To record a new verification result, pass `--output` with an ignored scratch JSON path. Preserve the checked-in evidence when rerunning after commit.

The complete baseline contains 522 tracked-file hashes and 16 concurrent untracked-file hashes. Only README and the decision log may differ among baseline files. The concurrent tracked QA place must still match its initial working-tree hash. The verifier also requires the original disposable copy and the build, inspector-test and secret-scan logs recorded under the baseline scratch directory. The checked-in verification JSON retains those tool outputs. After scratch cleanup, reproduce the copy and tooling results at those paths to rerun this preservation check.
