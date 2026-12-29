param([Parameter(Mandatory)][string]$OutputRoot, [string]$RootProfileSource)
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$null = & (Join-Path $repository 'tests/persistence-readiness/BuildHarness.ps1') -OutputRoot $OutputRoot
$output = (Resolve-Path -LiteralPath $OutputRoot).Path
$projectPath = Join-Path $output 'harness.project.json'
$project = Get-Content -LiteralPath $projectPath -Raw | ConvertFrom-Json -AsHashtable
$unit = $project.tree.ServerStorage.UnitTest
$rootProfile = if ($RootProfileSource) { (Resolve-Path -LiteralPath $RootProfileSource).Path } else { Join-Path $repository 'src/server/ProfileService.lua' }
$unit.ProductionTemplate.ProfileService = @{'$path' = $rootProfile}
$unit.SessionTemplates.Root.ProfileService = @{'$path' = $rootProfile}
$unit.Cases.Accounting_Test = @{'$path' = (Join-Path $PSScriptRoot 'Accounting_Test.lua')}
$unit.Cases.RecoveryGate_Test = @{'$path' = (Join-Path $PSScriptRoot 'RecoveryGate_Test.lua')}
# Exercise current root adapters using the established J-only fake-store seam.
$native = [IO.File]::ReadAllText((Join-Path $repository 'src/server/DataStoreAdapter.lua'))
$seam = 'local store: any = nil'
if ([regex]::Matches($native, [regex]::Escape($seam)).Count -ne 1) { throw 'Root native adapter injection seam changed' }
[IO.File]::WriteAllText((Join-Path $output 'RootNative.lua'), $native.Replace($seam, 'local store: any = require(script.Parent.FakeStore).instance'))
$rootMock = @{
    '$className' = 'Folder'
    ProfileService = @{'$path' = $rootProfile}
    MockPersistence = @{'$path' = (Join-Path $repository 'src/server/MockPersistence.lua')}
    DataStoreAdapter = @{'$path' = (Join-Path $output 'DataStoreAdapter.lua')}
    StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
}
$unit.RootRealMockTemplate = $rootMock
$unit.RootNativeTemplate = @{
    '$className' = 'Folder'
    ProfileService = @{'$path' = $rootProfile}
    MockPersistence = @{'$path' = (Join-Path $output 'RootNativeWrapper.lua')}
    DataStoreAdapter = @{'$path' = (Join-Path $output 'RootNative.lua')}
    StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    FakeStore = @{'$path' = (Join-Path $repository 'tests/economy-readiness/FakeStore.lua')}
}
[IO.File]::WriteAllText((Join-Path $output 'RootNativeWrapper.lua'), @'
local store = require(script.Parent.FakeStore).instance
local adapter = require(script.Parent.DataStoreAdapter).new("ROOT_LOCAL_ONLY", "Review_", 120)
adapter.reviewStore = store
function adapter:record(userId) return store:record("Review_" .. tostring(userId)) end
function adapter:diagnostics() return store:diagnostics() end
return adapter
'@)
$review = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-readiness/Review_Test.lua'))
$review = $review.Replace('RealMockTemplate', 'RootRealMockTemplate').Replace('NativeTemplate', 'RootNativeTemplate')
$review = $review.Replace('Fixture.new(t)', 'Fixture.new(t, "ProductionTemplate")').Replace('Fixture.new(t, nil,', 'Fixture.new(t, "ProductionTemplate",')
$review = $review.Replace('candidate', 'root service')
[IO.File]::WriteAllText((Join-Path $output 'RootReview_Test.lua'), $review)
$unit.Cases.RootReview_Test = @{'$path' = (Join-Path $output 'RootReview_Test.lua')}
$runnerPath = Join-Path $output 'RunUnitTest.lua'
$runner = [IO.File]::ReadAllText($runnerPath)
$guard = 'or group == "Production", "unknown group")'
if (-not $runner.Contains($guard)) { throw 'Audit group seam changed' }
$runner = $runner.Replace($guard, 'or group == "Production" or group == "Accounting" or group == "RootReview" or group == "RecoveryGate", "unknown group")')
$seam = "`t`tend, debug.traceback)"
$registration = ''
foreach ($group in @('Accounting', 'RootReview', 'RecoveryGate')) {
    $registration += "`t`t`tif group == `"$group`" then`n`t`t`t`tthisRun.group = `"$group`"`n`t`t`t`trequire(script.Parent.Cases.$($group)_Test)(t)`n`t`t`tend`n"
}
if ([regex]::Matches($runner, [regex]::Escape($seam)).Count -ne 1) { throw 'Audit runner registration changed' }
[IO.File]::WriteAllText($runnerPath, $runner.Replace($seam, $registration + $seam))
$project.name = 'SAN-00611-Persistence-Audit'
$project | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $projectPath -Encoding utf8NoBOM
function Get-AuditInput($Node) {
    if ($Node -is [System.Collections.IDictionary]) {
        foreach ($key in $Node.Keys) {
            if ($key -eq '$path') { [string]$Node[$key] } else { Get-AuditInput $Node[$key] }
        }
    }
}
$inputs = @(Get-AuditInput $project.tree) + @($projectPath, $PSCommandPath)
[ordered]@{
    purpose = '006.11 active root accounting and adapter audit plus preserved candidate regressions'
    builtAtUtc = [DateTime]::UtcNow.ToString('o')
    files = @($inputs | Sort-Object -Unique | ForEach-Object { @{path=$_;sha256=(Get-FileHash -LiteralPath $_).Hash} })
} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $output 'audit-manifest.json') -Encoding utf8NoBOM
& rojo build $projectPath --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Audit harness build failed' }
Write-Output (Join-Path $output 'Harness.rbxl')
