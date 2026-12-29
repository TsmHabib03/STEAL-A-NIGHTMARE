# Assignment 006.1R-J readiness checks

These review-only checks leave known compatibility failures visible. A red result is evidence for the readiness decision. This suite does not repair or integrate any implementation.

## Build and run

From the repository root, run the following with the existing Rojo installation.

```powershell
& ./tests/economy-readiness/BuildHarness.ps1
```

Open the new temporary Harness.rbxl in a disposable Studio. Leave FULLMAP, snapshots and the active visual QA place untouched. Verify zero PlaceId/GameId and the disabled UnitTestRunner, then start Play. Execute on the server.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Review")
```

Poll with a separate server command.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

Collect diagnostic records with poll(1, 5) and poll(6, 5). Save Studio Output. Stop Play after collection. Use fresh Play for repetition, disposing the intentionally abandoned defect fixtures.

The saved result is 8 cases, 1 pass, 7 failures and zero unexpected timeouts in both runs. See the [readiness report](../../docs/ASSIGNMENT_006_1R_J_INTEGRATION_READINESS.md).

## Isolation and test seam

The builder reads the unchanged I ProfileService and the actual production MockPersistence and DataStoreAdapter. It writes only a newly created temporary directory. No existing Rojo project is changed or synced.

The generated DataStoreAdapter copy changes exactly one initializer, replacing `local store: any = nil` with `local store: any = require(script.Parent.FakeStore).instance`. This prefills the storage handle, so the original Connect method returns before obtaining DataStoreService. Acquire, Update and Release callback bodies remain identical to production. FakeStore never obtains a real storage service.

FakeStore models cloned in-memory values, nil callback cancellation, a side-effect-then-error fault, and the documented clearing of omitted user-ID/metadata callback returns. It does not model the Roblox backend, callback retries, throttling, cache, serialization or distributed timing.

NativeWrapper adds inspection methods to the test adapter instance. RealMockTemplate uses the production MockPersistence source unchanged. Its private records have no inspection API, so the reused fixture can record a diagnostic getter error for that template. J01 checks its normal public service result and revision. J07 exercises the mock's public adapter methods directly. Those diagnostic getter errors do not change the recorded test outcomes.

Fixture, BarrierAdapter and the bounded asynchronous runner are reused from I. Only the generated runner's group/module names are changed to select Review_Test. Each case uses the existing t.test convention, fresh cloned modules and registered cleanup. There is no new framework dependency. The existing 2-second barrier, 3-second worker/cleanup and 8-second case guards remain in effect.

The entry/release barrier establishes the Shutdown-versus-Load interleaving. Clock values do not decide that ordering. The native adapter retains its existing DateTime calls, while the generation test uses an explicitly released lease and has no expiry wait.

All generated compositions select Mock. The barrier and real-mock templates use an inert DataStore constructor sentinel. The native-adapter template composes the copied adapter with FakeStore through its mock dependency slot. This deliberately bypasses production composition for component compatibility checks. It does not establish production startup readiness.

No gameplay, visual QA, cloud durability or real-player lifecycle acceptance is claimed.
