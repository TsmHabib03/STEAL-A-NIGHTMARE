param([string]$OutputRoot = (Join-Path (Get-Location) ('scratch/assignment0065-' + [guid]::NewGuid().ToString('N'))))
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
# Preserve historical subjects and assertions. Extend the composition only.
$null = & (Join-Path $repository 'tests/persistence-acceptance/BuildHarness.ps1') -OutputRoot $OutputRoot
$output = (Resolve-Path -LiteralPath $OutputRoot).Path
$projectPath = Join-Path $output 'harness.project.json'
$project = Get-Content -LiteralPath $projectPath -Raw | ConvertFrom-Json -AsHashtable
$unit = $project.tree.ServerStorage.UnitTest
$source = Join-Path $repository 'Assignment006-Isolated/Closure0065/src/server'
$unit.IncomeJournal = @{'$path' = (Join-Path $source 'IncomeJournal.lua')}
$unit.BarrierAdapter = @{'$path' = (Join-Path $PSScriptRoot 'JournalBarrierAdapter.lua')}
$unit.SessionFixture = @{'$path' = (Join-Path $PSScriptRoot 'SessionFixture.lua')}
function Write-ReliabilityFile([string]$Name, [string]$Content) {
    [IO.File]::WriteAllText((Join-Path $output $Name), $Content)
}
function New-ReliabilityTemplate([string]$MockPath, [string]$NativePath) {
    return @{
        '$className' = 'Folder'
        ProfileService = @{'$path' = (Join-Path $source 'ProfileService.lua')}
        IncomeJournal = @{'$path' = (Join-Path $source 'IncomeJournal.lua')}
        ReceiptMigration = @{'$path' = (Join-Path $source 'ReceiptMigration.lua')}
        MockPersistence = @{'$path' = $MockPath}
        DataStoreAdapter = @{'$path' = $NativePath}
        StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    }
}
$unit.ProposalTemplate = New-ReliabilityTemplate (Join-Path $output 'MockPersistence.lua') (Join-Path $output 'DataStoreAdapter.lua')
Write-ReliabilityFile 'SessionMock.lua' 'return require(script.Parent.Parent.StoreRegistry).get(script.Parent:GetAttribute("StoreId"))'
$unit.SessionTemplates.Closure0065 = New-ReliabilityTemplate (Join-Path $output 'SessionMock.lua') (Join-Path $output 'DataStoreAdapter.lua')
$unit.RealMockTemplate = New-ReliabilityTemplate (Join-Path $source 'MockPersistence.lua') (Join-Path $source 'DataStoreAdapter.lua')
Write-ReliabilityFile 'NativeWrapper.lua' @'
local store = require(script.Parent.FakeStore).instance
local adapter = require(script.Parent.DataStoreAdapter).new("LOCAL_CONTRACT_ONLY", "Review_", 120, {
    Store = store, Now = function() return store.Now end,
})
adapter.reviewStore = store
function adapter:record(userId) return store:record("Review_" .. tostring(userId)) end
function adapter:diagnostics() return store:diagnostics() end
return adapter
'@
$unit.NativeTemplate = New-ReliabilityTemplate (Join-Path $output 'NativeWrapper.lua') (Join-Path $source 'DataStoreAdapter.lua')
$unit.NativeTemplate.FakeStore = @{'$path' = (Join-Path $PSScriptRoot 'FakeStore.lua')}
$review = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-readiness/Review_Test.lua'))
# Change subject labels only. Keep every historical assertion intact.
$review = $review.Replace('production Mock', 'isolated 006.5 Mock').Replace('real Mock', 'isolated Mock').Replace('candidate', '006.5 service')
Write-ReliabilityFile 'Review_Test.lua' $review
$unit.Cases.Review_Test = @{'$path' = (Join-Path $output 'Review_Test.lua')}
$regression = [IO.File]::ReadAllText((Join-Path $repository 'tests/persistence-reliability/Reliability_Test.lua')).Replace('Reliability0064','Closure0065')
Write-ReliabilityFile 'Reliability_Test.lua' $regression
$unit.Cases.Closure_Test = @{'$path' = (Join-Path $PSScriptRoot 'Closure_Test.lua')}
$unit.Cases.Reliability_Test = @{'$path' = (Join-Path $output 'Reliability_Test.lua')}
$cases = [IO.File]::ReadAllText((Join-Path $repository 'tests/persistence-acceptance/Persistence_Test.lua'))
$seam = '{"Candidate", "Root"}'
if ([regex]::Matches($cases, [regex]::Escape($seam)).Count -ne 1) { throw 'Persistence subject seam changed' }
Write-ReliabilityFile 'RemediatedPersistence_Test.lua' ($cases.Replace($seam, '{"Closure0065"}'))
$unit.Cases.RemediatedPersistence_Test = @{'$path' = (Join-Path $output 'RemediatedPersistence_Test.lua')}
# Preserve historical assertions separately. These contract cases strengthen the
# shutdown completion check and seed the legacy data actually written by HatchStarter.
$contract = $cases.Replace($seam, '{"Closure0065"}')
$oldP10 = @'
			f.adapter:awaitEntered("load") ok(f.service.Shutdown())
			f.adapter:release("load") local loaded = f:await(job)
'@
$newP10 = @'
			f.adapter:awaitEntered("load")
			local completed, _, status = f.service.Shutdown()
			expect.falsy(completed) expect.truthy(status.Accepted) expect.falsy(status.Completed)
			f.adapter:release("load") local loaded = f:await(job)
			ok(f.service.AwaitShutdown(1))
			expect.equal(f.service.GetShutdownStatus().State, "Completed")
			expect.equal(f.adapter.leases[f.player.UserId], nil)
'@
$contract = $contract.Replace("`r`n", "`n")
if (-not $contract.Contains($oldP10)) { throw 'P10 contract seam changed' }
Write-ReliabilityFile 'ContractPersistence_Test.lua' ($contract.Replace($oldP10, $newP10))
$unit.Cases.ContractPersistence_Test = @{'$path' = (Join-Path $output 'ContractPersistence_Test.lua')}
$legacySeam = 'data.Coins -= 10 data.Receipts.LEGACY = "saved-result" return true, nil, "saved-result"'
if ([regex]::Matches($review, [regex]::Escape($legacySeam)).Count -ne 1) { throw 'Legacy fixture seam changed' }
$contractReview = $review.Replace('data.Coins -= 10 data.Receipts.LEGACY = "saved-result" return true, nil, "saved-result"', 'data.Coins -= 100 data.StarterHatched = true data.StarterEggAvailable = false data.Creatures["saved-result"] = {SpeciesId = "NM001", Bound = true} data.Receipts.LEGACY = "saved-result" return true, nil, "saved-result"')
$contractReview = $contractReview.Replace('local invoked = false', 'f.adapter:plan("migration", "Committed") local invoked = false')
Write-ReliabilityFile 'ContractReadiness_Test.lua' $contractReview
$unit.Cases.ContractReadiness_Test = @{'$path' = (Join-Path $output 'ContractReadiness_Test.lua')}

$runnerPath = Join-Path $output 'RunUnitTest.lua'
$runner = [IO.File]::ReadAllText($runnerPath)
$guard = 'or group == "Persistence", "unknown group")'
if (-not $runner.Contains($guard)) { throw 'Runner group seam changed' }
$runner = $runner.Replace($guard, 'or group == "Persistence" or group == "Review" or group == "Reliability" or group == "RemediatedPersistence" or group == "Closure" or group == "ContractPersistence" or group == "ContractReadiness", "unknown group")')
$endSeam = "`t`tend, debug.traceback)"
$addition = ''
foreach ($group in @('Review', 'Reliability', 'RemediatedPersistence', 'Closure', 'ContractPersistence', 'ContractReadiness')) {
    $addition += "`t`t`tif group == `"$group`" then`n`t`t`t`tthisRun.group = `"$group`"`n`t`t`t`trequire(script.Parent.Cases.$($group)_Test)(t)`n`t`t`tend`n"
}
if ([regex]::Matches($runner, [regex]::Escape($endSeam)).Count -ne 1) { throw 'Runner registration seam changed' }
Write-ReliabilityFile 'RunUnitTest.lua' ($runner.Replace($endSeam, $addition + $endSeam))
$project.name = 'SAN-0065-Isolated-Reliability'
$project | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $projectPath -Encoding utf8NoBOM
function Get-ReliabilityMappedPath($Node) {
    if ($Node -is [System.Collections.IDictionary]) {
        foreach ($key in $Node.Keys) {
            if ($key -eq '$path') { [string]$Node[$key] }
            else { Get-ReliabilityMappedPath $Node[$key] }
        }
    }
}
$inputs = @(Get-ReliabilityMappedPath $project.tree) + @($projectPath, $PSCommandPath,
    (Join-Path $repository 'tests/economy-readiness/Review_Test.lua'),
    (Join-Path $repository 'tests/persistence-reliability/Reliability_Test.lua'),
    (Join-Path $repository 'tests/persistence-reliability/BuildHarness.ps1'),
    (Join-Path $repository 'tests/persistence-acceptance/Persistence_Test.lua'),
    (Join-Path $repository 'tests/persistence-acceptance/BuildHarness.ps1'),
    (Join-Path $repository 'tests/economy-recovery/BuildHarness.ps1'))
[ordered]@{
    purpose = '006.5 isolated remediation with unchanged root and I persistence controls'
    builtAtUtc = [DateTime]::UtcNow.ToString('o')
    subjects = @{Recovery='Closure0065 plus unchanged production negative control';Persistence='unchanged I Candidate and actual Root';RemediatedPersistence='Closure0065 with barrier store';Review='Closure0065 service and isolated adapters'}
    files = @($inputs | Sort-Object -Unique | ForEach-Object {@{path=$_;sha256=(Get-FileHash -LiteralPath $_).Hash}})
} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $output 'reliability-manifest.json') -Encoding utf8NoBOM
& rojo build $projectPath --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Reliability harness build failed' }
Write-Output (Join-Path $output 'Harness.rbxl')
