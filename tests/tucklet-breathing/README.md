# Tucklet breathing candidate review

Assignment 006.8 creates an isolated candidate from the approved scale breath. Its [report](../../docs/ASSIGNMENT_006_8_TUCKLET_BREATHING_ADAPTATION_REPORT.md) records runtime results, visual limitations and the approval gate. These files are outside production Rojo ownership.

## Candidate and source

`NM001_Tucklet_Breathing_TR_0068_Candidate01` retains the approved source in `blender/models/NM001_Tucklet_v003.blend`. Its new blend and FBX are in the respective `candidates` directories. JSON stores desired actual bone offsets. The `.rbxmx` stores animation-space translations divided by the measured canonical model scale, approximately 0.01. Keep those representations distinct.

Only Puff receives changing location and quaternion channels. The authoring script derives every sample from the evaluated approved mesh using weighted rigid least squares. Root, both corners and Carry remain fixed. The original action remains in the candidate blend, with its scale channels intact. The candidate action has identity scale.

## Reproduce the read-only audit

Run from the repository root with Blender 5.3.1 and Python with Pillow available.

```powershell
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' `
  --background --factory-startup `
  --python tests/tucklet-breathing/InspectCandidate.py -- `
  --root (Get-Location).Path --render
python tests/tucklet-breathing/ComposeComparison.py
python tests/tucklet-breathing/VerifyEvidence.py
```

The Blender audit opens approved and candidate files read-only, checks their static fingerprints, evaluates the candidate action and reimports its FBX. It regenerates the export-audit JSON and optional render frames in ignored scratch. The composer creates a silent side-by-side GIF from actual renders. Run evidence regeneration in a review worktree if preserving the checked-in artifact bytes is important. The verifier reads evidence without contacting Roblox or changing files unless an explicit `--output` path is supplied.

`blender/scripts/TuckletBreathingCandidate0068.py` is the authoring source. It refuses to overwrite existing candidate output paths. Preserve Candidate01 and choose a new candidate identity and paths for further authoring. Do not delete the approved source to satisfy that guard.

## Studio Play procedure

1. Copy root FULLMAP byte-for-byte into a uniquely named ignored scratch directory. Open that disposable copy in an unused Studio window. Verify the target window, PlaceId 0, GameId 0 and embedded `StorageConfig.Adapter = "Mock"`. Keep API settings unchanged and Rojo disconnected.
2. Start single-client Play. Invoke `ReplicatedStorage.NightmareRemotes.Request` normally from Client with `{Action="GetState"}`, followed by `{Action="HatchStarter", OperationId="<unique review ID>"}`. Respect the existing request-rate limit. No currency or profile injection is needed.
3. Move the disposable character near its assigned home plot through Server diagnostics. Invoke `{Action="Place", CreatureId="<returned ID>", Slot=1}` from Client. Confirm one bound NM001 and rate 1.
4. Read the candidate JSON from disk into the tool caller. Evaluate [BuildSequence.lua](BuildSequence.lua) on Client as a function returning the builder. Call it with the parsed JSON and `Workspace["Displayed_" .. creatureId]`. Parent its returned sequence to ReplicatedStorage only for this Play session. The builder checks model scale and encodes translations in canonical animation units.
5. Evaluate [Preview.lua](Preview.lua) as a module body on Client and retain its return in `shared.Assignment0068Preview`. Call `start(model, sequence)`. The returned temporary registration is Studio-only and performs no upload. Require zero existing tracks before starting.
6. After the track loads, call `reviewCamera()`. Leave the disposable Studio window restored with its Client viewport visible. The persistent RenderStep camera avoids ordinary camera-controller replacement. Studio MCP still may return a blank world if the window is minimized. A nonblank capture must be inspected visually.
7. Use `seek(0)`, `seek(2)`, `seek(3)` and `seek(3.999)` for neutral, peak expansion, contraction and the end of the cycle. Each seek pauses the track and waits two Heartbeats. Capture and retain each actual Client viewport. Repeat `seek(0)` after the end capture for a boundary comparison. Do not substitute source renders for Studio evidence.
8. Run `observeLoops(6)` and poll `Observation`. The asynchronous observer has a 27-second deadline. Use a 28-second caller deadline and 15-second timeout on each individual tool invocation. Expect `Complete`, six wraps, changing Puff, fixed other bones, fixed model pivot and near-neutral samples after each wrap. Numeric success alone does not establish visual acceptance.
9. Check ordinary GetState again, continuing income, one creature, slot 1 and the display's rest bounding-box bottom against its pedestal top. The renderer's skinned surface needs separate visible inspection because Model.GetBoundingBox does not measure animated vertex bounds.
10. Call `stop()`, remove only the temporary candidate sequence, verify zero playing tracks, then stop Play without saving. Recheck FULLMAP, approved assets, protected snapshots and concurrent-work hashes.

If captures are blank, retain the failed evidence and report BLOCKED. A recording may help test smoothness when the viewport renders, but audio must be excluded from the comparison package. No diagnostic installs production startup or changes the saved original clip.

## Reversibility

Nothing references Candidate01 in production. Removing its temporary Play objects and stopping Play restores the test session. A future rejection can retain this candidate as historical evidence. Any later approved production integration must be a separate scoped change with reference, startup, lifetime, fallback and multiplayer tests. Any Roblox upload requires separate authorization.
