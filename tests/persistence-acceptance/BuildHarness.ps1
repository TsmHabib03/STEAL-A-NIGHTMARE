param([string]$OutputRoot = (Join-Path (Get-Location) ('scratch/assignment0063-persistence-' + [guid]::NewGuid().ToString('N'))))
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
# Extend the existing I composition without editing any historical harness.
$null = & (Join-Path $repository 'tests/economy-recovery/BuildHarness.ps1') -OutputRoot $OutputRoot
$output = (Resolve-Path -LiteralPath $OutputRoot).Path
$projectPath = Join-Path $output 'harness.project.json'
$project = Get-Content -LiteralPath $projectPath -Raw | ConvertFrom-Json -AsHashtable
$unit = $project.tree.ServerStorage.UnitTest
$unit.StoreRegistry = @{'$path' = (Join-Path $PSScriptRoot 'StoreRegistry.lua')}
$unit.SessionFixture = @{'$path' = (Join-Path $PSScriptRoot 'SessionFixture.lua')}
$unit.Cases.Persistence_Test = @{'$path' = (Join-Path $PSScriptRoot 'Persistence_Test.lua')}
$wrapper = Join-Path $output 'SessionMock.lua'
[IO.File]::WriteAllText($wrapper, 'return require(script.Parent.Parent.StoreRegistry).get(script.Parent:GetAttribute("StoreId"))')
$unit.SessionTemplates = @{'$className' = 'Folder'}
foreach ($subject in @('Candidate', 'Root')) {
    $profile = if ($subject -eq 'Candidate') { 'Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua' } else { 'src/server/ProfileService.lua' }
    $unit.SessionTemplates[$subject] = @{
        '$className' = 'Folder'
        ProfileService = @{'$path' = (Join-Path $repository $profile)}
        MockPersistence = @{'$path' = $wrapper}
        DataStoreAdapter = @{'$path' = (Join-Path $output 'DataStoreAdapter.lua')}
        StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    }
}
$runner = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-recovery/RunUnitTest.lua'))
$guard = 'assert(group == nil or group == "Original21" or group == "Targeted", "unknown group")'
if (-not $runner.Contains($guard)) { throw 'Historical runner group guard changed' }
$runner = $runner.Replace($guard, 'assert(group == nil or group == "Original21" or group == "Targeted" or group == "Persistence", "unknown group")')
$seam = "`t`tend, debug.traceback)"
if ([regex]::Matches($runner, [regex]::Escape($seam)).Count -ne 1) { throw 'Historical runner registration seam changed' }
$addition = "`t`t`tif group == `"Persistence`" then`n`t`t`t`tthisRun.group = `"Persistence`"`n`t`t`t`trequire(script.Parent.Cases.Persistence_Test)(t)`n`t`t`tend`n"
$runner = $runner.Replace($seam, $addition + $seam)
[IO.File]::WriteAllText((Join-Path $output 'RunUnitTest.lua'), $runner)
$unit.RunUnitTest = @{'$path' = (Join-Path $output 'RunUnitTest.lua')}
$project | ConvertTo-Json -Depth 25 | Set-Content -LiteralPath $projectPath -Encoding utf8NoBOM
# Enumerate actual Rojo inputs, including inherited I fixtures and shared config.
# Build tooling is recorded separately from the runtime composition.
function Get-HarnessMappedPath {
    param($Node)
    if ($Node -is [System.Collections.IDictionary]) {
        foreach ($key in $Node.Keys) {
            if ($key -eq '$path') { [string]$Node[$key] }
            else { Get-HarnessMappedPath -Node $Node[$key] }
        }
    }
}
$inputs = @(Get-HarnessMappedPath -Node $project.tree) + @($projectPath)
[ordered]@{purpose='006.3 mock session acceptance, extending I harness';builtAtUtc=[DateTime]::UtcNow.ToString('o');files=@($inputs|Sort-Object -Unique|ForEach-Object{@{path=$_;sha256=(Get-FileHash -LiteralPath $_).Hash}})} |
    ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $output 'acceptance-manifest.json') -Encoding utf8NoBOM
& rojo build $projectPath --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Persistence acceptance Rojo build failed' }
Write-Output (Join-Path $output 'Harness.rbxl')
