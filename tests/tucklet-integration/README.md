# Approved Tucklet idle integration checks

Candidate01 is approved in Assignment 006.10. These controls exercise the existing production display service in a disposable copy of the authoritative FULLMAP. They contain no production economy or persistence changes.

## Saved results

The [report](../../docs/ASSIGNMENT_006_10_TUCKLET_IDLE_INTEGRATION_REPORT.md) records two passing 28-case sessions, three measured animation wraps, hatch, placement, continuing income and a separate real five-second deadline test. The [runtime evidence](../../docs/evidence/assignment00610-runtime.json) contains bone samples, phase samples, bounds, startup timing, all case results and source hashes.

```powershell
python tests/tucklet-integration/VerifyIntegration.py
```

Verification is read-only unless `--output` is supplied. Historical 006.8 and 006.9 verifiers enforce their original unintegrated state and should be run against their historical commits. Keep those original verifiers unchanged.

## Reproduce in Studio

1. Use an existing disposable FULLMAP copy with automatic bulk Rojo sync disconnected. Keep the root FULLMAP and QA copy untouched. Confirm a local unpublished place and `StorageConfig.Adapter = "Mock"`.
2. In the Edit Command Bar, execute [Install.command.lua](Install.command.lua). It installs only the two presentation modules, the inspected CollectionService with its three presentation hooks and the exact existing encoded Candidate01 poses under `ServerStorage.NightmareAnimations.TuckletIdleCandidate01`. It leaves all persistence modules and scene assets unchanged. Run it once per fresh disposable copy.
3. For automated lifecycle checks, also execute [InstallTests.command.lua](InstallTests.command.lua) in Edit. All altered failure modules stay under the test-only `ServerStorage.Assignment00610FailureVariants` folder. Their changes never enter `src`.
4. Start a fresh single-player Play session. In the Client Command Bar execute [Gameplay.client.command.lua](Gameplay.client.command.lua). It hatches and places through the ordinary RemoteFunction and observes the configured request cooldown. The automatic animation requires no diagnostic Start call.
5. Execute [Observe.client.command.lua](Observe.client.command.lua) in the Client Command Bar. The recorded fixture targets the owner's `Displayed_C00000001_12314797418`. For another Studio account, substitute the model name returned by the hatch and placement result. Read `shared.Assignment00610Observation` after approximately 9–12 seconds. It must reach `Complete` within its 14-second bound.
6. In the Server Command Bar set `game.ReplicatedStorage.Assignment00610Runtime:SetAttribute("Continue", true)` within the test's 60-second observation barrier. Read `game.ReplicatedStorage.Assignment00610Runtime.Value` after the checks finish. All 28 cases must pass.
7. Inspect the normally placed resident in the Play viewport. Restore the Studio window if minimized, select the displayed creature and frame it. Confirm subtle breathing, a grounded base and a smooth seam. Check the Animator for one four-second looping Idle track. The debug attributes `TuckletIdleState`, `TuckletIdleSource`, `TuckletIdleLoadSeconds` and `TuckletIdlePhaseSeconds` describe presentation status. They do not grant currency or alter ownership.
8. Stop Play. Remove the marked test Script and failure-variant folder in Edit. Leave the production presentation modules and mapped clip intact in this disposable working copy. No place save is required, and this procedure must not overwrite FULLMAP.

Do not call `require(CreatureAnimationService).Start()` directly through `execute_luau` while measuring duplicate initialization. In this environment its tool context loads a separate module instance from the running game's module cache. The ordinary test Script exercises the same service instance as CollectionService.

## Real deadline test

In Edit execute [InstallDeadline.command.lua](InstallDeadline.command.lua), then start fresh Play. Its isolated service clone keeps the production five-second configuration and delays the load return by 5.2 seconds. Read `game.ReplicatedStorage.Assignment00610Deadline.Value` after approximately six seconds. The observed result failed at 5.009 seconds, returned at 5.225 seconds and retained zero playing tracks. Stop Play and remove the marked deadline Script and folder. This test does not require a hatch.

## Regeneration and deployment boundary

`PrepareRuntime.py` regenerates the scoped installation and lifecycle commands from current source and every pose in the unchanged approved XML. It does not author animation motion. The separately retained deadline installer contains the tested service clone and its explicit delay injection.

`default.project.json` maps the existing XML into `ServerStorage.NightmareAnimations`. A source-only Rojo build includes the clip and scripts while the complete environment and imported mesh remain Studio-owned.

The configured local clip uses Roblox's supported `AnimationClipProvider:RegisterAnimationClip` path inside Studio. Its hash is temporary. Hosted playback requires a separately authorized uploaded Candidate01 asset and verified experience permissions. No upload or publication is part of this assignment. An unavailable source reports a failure and leaves gameplay operational.
