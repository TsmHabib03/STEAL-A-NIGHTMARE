# Assignment 006.3 persistence acceptance

This suite keeps failed requirements visible. It compares the unchanged I candidate and unchanged root ProfileService across 25 scenarios each. It does not repair persistence or select an integration candidate.

## Reproduce

Run from the repository root with PowerShell 7 and the existing Rojo installation.

```powershell
& ./tests/persistence-acceptance/BuildHarness.ps1
```

The builder extends the existing I harness under a unique ignored scratch directory. Open its returned Harness.rbxl in a disposable Studio with automatic sync disconnected. Verify PlaceId and GameId are zero, the configuration selects Mock, and UnitTestRunner is disabled. Start Play and execute the following on the server.

```lua
return require(game.ServerStorage.UnitTest.RunUnitTest).start(nil, "Persistence")
```

Poll in a separate command, allowing the start command to return before a worker reaches a barrier.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll()
)
```

Collect all cases with poll(1, 5), poll(6, 5), through poll(46, 5). The summary poll intentionally omits case records. Retain Output and the manifest. Stop Play. Repeat in fresh Play to discard module caches and intentionally abandoned failed fixtures.

The final two 006.3 runs each returned 50 executed, 36 passed, 14 failed and zero unexpected timeouts. Candidate passed 23/25. Root passed 13/25. The full [assignment report](../../docs/ASSIGNMENT_006_3_PERSISTENCE_AND_MAIN_READINESS.md) records every case and its interpretation.

Run the original I suite using start() in the I composition, or in this extended composition without a group. Its two final repeats passed 50/50. Run the separate J builder and start(nil, "Review") to reproduce adapter compatibility checks. J remained 1/8 twice.

## Architecture and bounds

- StoreRegistry creates one BarrierAdapter store per case and retires it at teardown. Cloned service modules can share that store to simulate different sessions. Candidate and Root use separate cases and stores.
- SessionFixture supplies structural test players, fresh module folders, planned outcomes and explicit entry/release barriers. No client RemoteFunction participates.
- A held Update or Acquire signals entry. The test changes income or invokes Close/Shutdown only after that signal, then explicitly releases the write. No delay establishes event ordering.
- Existing guards allow 2 seconds for adapter barrier entry, 3 seconds for workers and individual cleanup, and 8 seconds for each case. Outstanding adapter gates and workers are cancelled during teardown. Diagnostics record live session state, stored records, calls and planned outcomes before cleanup.
- There is no new test framework. The existing fallback t.test runner and BarrierAdapter are reused. No test module is mapped by the root Rojo project.
- DataStoreAdapter is an inert constructor sentinel in these compositions. StorageConfig chooses Mock with isolated timing. No DataStoreService handle is obtained.

## Contracts and simulation limits

P01–P23 cover initialization, existing profiles, checkpoint/reload, save and departure failures, retries, shutdown, interrupted transactions, structured receipt replay, conflicting revisions, concurrent players, stale writers and snapshot-income conservation.

P24 requires all accepted income to survive an interrupted session, following the assignment's strict requirement. AddIncome(13) returns true, then a fresh service reads the same store without a checkpoint. Both subjects reload 100 instead of 113. This remains a failure. A memory-only acceptance response cannot establish a durable promise.

SessionFixture.handoff is an explicit administrative lease reset. It simulates a process-loss boundary without running a real server restart or waiting for lease expiry. It does not prove fencing, acquisition generations or takeover behavior in the production adapters. J tests those component discrepancies separately.

P25 is a boundary diagnostic. A wholly new volatile mock returns the default 100 after another mock saved 113. Its passing result proves the fixture models volatility. It does not count as durable persistence acceptance.

Root has no generic structured-operation API. P14–P16 deliberately test the target contract, exposing that migration gap. P14 permits a planned Close write if the subject is dirty, so root's debit-refund side effect cannot conceal the intended replay assertion.

Only one source composition was used for both final acceptance runs. The later builder change enumerates all mapped runtime files for future manifests. It does not change generated Lua. The saved tested manifest remains the record of the executed composition.

## Evidence handling

The assignment evidence preserves two earlier harness-development runs separately. A ModuleScript multiple-return error in StoreRegistry was corrected, followed by P14's planned Close-write fixture correction. Both development runs are excluded from final acceptance totals. Expected results were retained.

Published JSON evidence aliases synthetic lease GUIDs consistently to test-lease-NNNN, preserving equality and identity relationships. These values are disposable test identities. No production token, credential, player record or cloud data was read. Original captures and the alias map remain in ignored assignment scratch. The narrow historical secret-scan rules remain unchanged.

## Approved source inspection

InspectAssets.py runs under the existing Blender executable in background mode. Pass the repository root and output JSON after --. It opens approved blend sources and imports existing FBX exports in memory, gathers geometry/rig/action/texture metadata and verifies the input hashes after inspection. It never saves, exports or uploads an asset.
