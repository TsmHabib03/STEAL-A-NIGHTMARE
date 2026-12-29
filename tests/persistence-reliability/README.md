# Assignment 006.4 isolated regression

Build from the repository root with PowerShell and the installed Rojo CLI.

```powershell
./tests/persistence-reliability/BuildHarness.ps1 -OutputRoot ('scratch/assignment0064-' + [guid]::NewGuid().ToString('N'))
```

Use a new output directory. Open its Harness.rbxl only in the spare local Studio. Leave owner-open FULLMAP, Economy and visual QA windows untouched. No automatic sync, DataStore activation, upload or publication is needed.

In a fresh server Play, select one group using the existing asynchronous runner.

```lua
local runner = require(game.ServerStorage.UnitTest.RunUnitTest)
return runner.start() -- 50 recovery cases against Reliability0064, with actual root negative control
-- Alternative groups, each in a new Play
-- return runner.start(nil, "Persistence") -- unchanged I and actual root, 50 original assertions
-- return runner.start(nil, "Review") -- eight unchanged J assertions, isolated 006.4 subjects
-- return runner.start(nil, "RemediatedPersistence") -- original 25 P assertions against Reliability0064
-- return runner.start(nil, "Reliability") -- 25 new lifecycle and callback cases
```

Poll in a separate command. Polling does not synchronize the tested operations.

```lua
return game:GetService("HttpService"):JSONEncode(
    require(game.ServerStorage.UnitTest.RunUnitTest).poll())
-- Then collect pages 1, 6, 11 and so on, at most five records per page
-- return game:GetService("HttpService"):JSONEncode(
--     require(game.ServerStorage.UnitTest.RunUnitTest).poll(1, 5))
```

Stop Play before each group and repeat the entire matrix in fresh Play. Save only disposable generated places if Studio prompts during close. Do not save protected snapshots or owner-open scenes.

Confirm Edit after stopping and Play with a Server DataModel after starting. A Studio command can report Game Started before the desired transition is observable. Retry the state transition if the confirmed mode is still Edit. Do not accept a missing server response as a test result.

## Subjects and assertions

The original Persistence group retains Candidate as historical Recovery0061I and Root as actual unchanged root. The supplementary RemediatedPersistence group changes only the subject list to Reliability0064. It does not change P assertions. Review retains all eight assertions, with labels identifying isolated 006.4 subjects. Recovery uses the original 50 assertions with the remediated proposal and unchanged root control. The recovery total includes deliberate harness diagnostics and the known production-defect negative control.

P10 still expects Shutdown to return true with Acquire held. The isolated service truthfully reports PendingLoads and fences eventual completion. P24 still requires memory-acknowledged income to survive interruption and remains unsupported. J06 still requires an unproven legacy receipt replay and remains blocked. The new tests do not replace those failures.

## Architecture and evidence

Historical builders, fixtures, assertions and source remain preserved. The 006.4 builder composes the isolated service, isolated adapters, original fixtures and a local FakeStore through explicit dependency slots. Native callback code is used unchanged. FakeStore can discard and replay callbacks, change the stored revision between attempts, throw before callbacks, or commit then throw. It rejects cached GetAsync. Mock uses the same isolated adapter callbacks with volatile storage.

All operation ordering uses the inherited explicit entry/release barriers. Case guards are eight seconds, cleanup and worker guards three seconds, adapter guards two seconds and queue waiters one second in this composition. These guards bound failures. They do not cause event ordering. Real backend calls can exceed these bounds and are outside this offline proof.

The manifest hashes runtime inputs, source test inputs and builder scripts. Original tool responses belong in ignored raw-evidence. Published evidence aliases synthetic lease GUIDs consistently, preserving identity relationships. Summaries must include all cases and every failure. No secret-scanner rule should be relaxed to publish synthetic tokens.

See [the adapter contract](../../Assignment006-Isolated/Reliability0064/ADAPTER_CONTRACT.md) and [the assignment report](../../docs/ASSIGNMENT_006_4_PERSISTENCE_RELIABILITY_REPORT.md) for remaining limitations and integration gates.

For the recorded directory layout, regenerate the public evidence with `python tests/persistence-reliability/PrepareEvidence.py <output-parent> --composition final-drained`. Raw captures are files containing arrays of tool responses under `<output-parent>/raw-evidence`. Use baseline-persistence.json, baseline-readiness.json and `<family>-run1.json`/`<family>-run2.json` for the five families shown above. The manifest is read from the named composition subdirectory. Source input hashes must match before results can be reused.
