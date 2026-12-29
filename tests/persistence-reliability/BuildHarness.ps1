param([string]$OutputRoot = (Join-Path (Get-Location) ('scratch/assignment0064-' + [guid]::NewGuid().ToString('N'))))
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
# Preserve historical subjects and assertions. Extend the composition only.
$null = & (Join-Path $repository 'tests/persistence-acceptance/BuildHarness.ps1') -OutputRoot $OutputRoot
$output = (Resolve-Path -LiteralPath $OutputRoot).Path
$projectPath = Join-Path $output 'harness.project.json'
$project = Get-Content -LiteralPath $projectPath -Raw | ConvertFrom-Json -AsHashtable
$unit = $project.tree.ServerStorage.UnitTest
$source = Join-Path $repository 'Assignment006-Isolated/Reliability0064/src/server'
$unit.SessionFixture = @{'$path' = (Join-Path $PSScriptRoot 'SessionFixture.lua')}
function Write-ReliabilityFile([string]$Name, [string]$Content) {
    [IO.File]::WriteAllText((Join-Path $output $Name), $Content)
}
function New-ReliabilityTemplate([string]$MockPath, [string]$NativePath) {
    return @{
        '$className' = 'Folder'
        ProfileService = @{'$path' = (Join-Path $source 'ProfileService.lua')}
        MockPersistence = @{'$path' = $MockPath}
        DataStoreAdapter = @{'$path' = $NativePath}
        StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    }
}
$unit.ProposalTemplate.ProfileService['$path'] = Join-Path $source 'ProfileService.lua'
Write-ReliabilityFile 'SessionMock.lua' 'return require(script.Parent.Parent.StoreRegistry).get(script.Parent:GetAttribute("StoreId"))'
$unit.SessionTemplates.Reliability0064 = New-ReliabilityTemplate (Join-Path $output 'SessionMock.lua') (Join-Path $output 'DataStoreAdapter.lua')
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
$review = $review.Replace('production Mock', 'isolated 006.4 Mock').Replace('real Mock', 'isolated Mock').Replace('candidate', '006.4 service')
Write-ReliabilityFile 'Review_Test.lua' $review
$unit.Cases.Review_Test = @{'$path' = (Join-Path $output 'Review_Test.lua')}
$unit.Cases.Reliability_Test = @{'$path' = (Join-Path $PSScriptRoot 'Reliability_Test.lua')}
$cases = [IO.File]::ReadAllText((Join-Path $repository 'tests/persistence-acceptance/Persistence_Test.lua'))
$seam = '{"Candidate", "Root"}'
if ([regex]::Matches($cases, [regex]::Escape($seam)).Count -ne 1) { throw 'Persistence subject seam changed' }
Write-ReliabilityFile 'RemediatedPersistence_Test.lua' ($cases.Replace($seam, '{"Reliability0064"}'))
$unit.Cases.RemediatedPersistence_Test = @{'$path' = (Join-Path $output 'RemediatedPersistence_Test.lua')}
$runnerPath = Join-Path $output 'RunUnitTest.lua'
$runner = [IO.File]::ReadAllText($runnerPath)
$guard = 'or group == "Persistence", "unknown group")'
if (-not $runner.Contains($guard)) { throw 'Runner group seam changed' }
$runner = $runner.Replace($guard, 'or group == "Persistence" or group == "Review" or group == "Reliability" or group == "RemediatedPersistence", "unknown group")')
$endSeam = "`t`tend, debug.traceback)"
$addition = ''
foreach ($group in @('Review', 'Reliability', 'RemediatedPersistence')) {
    $addition += "`t`t`tif group == `"$group`" then`n`t`t`t`tthisRun.group = `"$group`"`n`t`t`t`trequire(script.Parent.Cases.$($group)_Test)(t)`n`t`t`tend`n"
}
if ([regex]::Matches($runner, [regex]::Escape($endSeam)).Count -ne 1) { throw 'Runner registration seam changed' }
Write-ReliabilityFile 'RunUnitTest.lua' ($runner.Replace($endSeam, $addition + $endSeam))
$project.name = 'SAN-0064-Isolated-Reliability'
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
    (Join-Path $repository 'tests/persistence-acceptance/Persistence_Test.lua'),
    (Join-Path $repository 'tests/persistence-acceptance/BuildHarness.ps1'),
    (Join-Path $repository 'tests/economy-recovery/BuildHarness.ps1'))
[ordered]@{
    purpose = '006.4 isolated remediation with unchanged root and I persistence controls'
    builtAtUtc = [DateTime]::UtcNow.ToString('o')
    subjects = @{Recovery='Reliability0064 plus unchanged production negative control';Persistence='unchanged I Candidate and actual Root';RemediatedPersistence='Reliability0064 with barrier store';Review='Reliability0064 service and isolated adapters'}
    files = @($inputs | Sort-Object -Unique | ForEach-Object {@{path=$_;sha256=(Get-FileHash -LiteralPath $_).Hash}})
} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $output 'reliability-manifest.json') -Encoding utf8NoBOM
& rojo build $projectPath --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Reliability harness build failed' }
Write-Output (Join-Path $output 'Harness.rbxl')
