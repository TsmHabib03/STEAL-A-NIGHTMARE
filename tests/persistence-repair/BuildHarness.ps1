param([Parameter(Mandatory)][string]$OutputRoot, [string]$SourceRoot = 'src/server')
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$null = & (Join-Path $repository 'tests/persistence-readiness/BuildHarness.ps1') -OutputRoot $OutputRoot
$output = (Resolve-Path -LiteralPath $OutputRoot).Path
$source = (Resolve-Path -LiteralPath $SourceRoot).Path
$projectPath = Join-Path $output 'harness.project.json'
$project = Get-Content -Raw -LiteralPath $projectPath | ConvertFrom-Json -AsHashtable
$unit = $project.tree.ServerStorage.UnitTest
function New-GameTemplate([string]$MockPath, [string]$NativePath) {
    $template = @{'$className'='Folder';
        ProfileService=@{'$path'=(Join-Path $source 'ProfileService.lua')};
        MockPersistence=@{'$path'=$MockPath};DataStoreAdapter=@{'$path'=$NativePath};
        StorageConfig=@{'$path'=(Join-Path $output 'StorageConfig.lua')}}
    foreach ($name in @('IncomeJournal','ReceiptMigration','PersistenceBudget','PersistencePolicy')) {
        $path = Join-Path $source ($name+'.lua')
        if (-not (Test-Path -LiteralPath $path)) { $path = Join-Path $repository ('Assignment006-Isolated/Readiness0066/src/server/'+$name+'.lua') }
        $template[$name] = @{'$path'=$path}
    }
    return $template
}
$sentinel = Join-Path $output 'DataStoreAdapter.lua'
$unit.ProductionTemplate = New-GameTemplate (Join-Path $output 'MockPersistence.lua') $sentinel
$unit.ProposalTemplate = New-GameTemplate (Join-Path $output 'MockPersistence.lua') $sentinel
$unit.SessionTemplates.Root = New-GameTemplate (Join-Path $output 'SessionMock.lua') $sentinel
$unit.SessionTemplates.Game = New-GameTemplate (Join-Path $output 'SessionMock.lua') $sentinel
$unit.RealMockTemplate = New-GameTemplate (Join-Path $source 'MockPersistence.lua') (Join-Path $source 'DataStoreAdapter.lua')
$nativeSource = [IO.File]::ReadAllText((Join-Path $source 'DataStoreAdapter.lua'))
if ($nativeSource.Contains('local store: any = nil')) {
    # Original root before repair has no dependency constructor. This generated
    # copy prefills the store and never obtains a DataStoreService handle.
    [IO.File]::WriteAllText((Join-Path $output 'GameNative.lua'), $nativeSource.Replace('local store: any = nil','local store: any = require(script.Parent.FakeStore).instance'))
    $nativePath = Join-Path $output 'GameNative.lua'
} else { $nativePath = Join-Path $source 'DataStoreAdapter.lua' }
$unit.NativeTemplate = New-GameTemplate (Join-Path $output 'NativeWrapper.lua') $nativePath
$unit.NativeTemplate.FakeStore = @{'$path'=(Join-Path $repository 'tests/persistence-closure/FakeStore.lua')}
$unit.RootRealMockTemplate = $unit.RealMockTemplate
$unit.RootNativeTemplate = $unit.NativeTemplate
foreach ($name in @('Accounting','RecoveryGate')) { $unit.Cases[($name+'_Test')] = @{'$path'=(Join-Path $repository ('tests/persistence-audit/'+$name+'_Test.lua'))} }
$review = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-readiness/Review_Test.lua')).Replace('RealMockTemplate','RootRealMockTemplate').Replace('NativeTemplate','RootNativeTemplate')
$review = $review.Replace('Fixture.new(t)', 'Fixture.new(t, "ProductionTemplate")').Replace('Fixture.new(t, nil,','Fixture.new(t, "ProductionTemplate",')
[IO.File]::WriteAllText((Join-Path $output 'RootReview_Test.lua'),$review)
$unit.Cases.RootReview_Test = @{'$path'=(Join-Path $output 'RootReview_Test.lua')}
foreach ($name in @('ContractPersistence','Closure','Reliability','Production')) {
    $original = [IO.File]::ReadAllText($unit.Cases[($name+'_Test')]['$path'])
    [IO.File]::WriteAllText((Join-Path $output ('Game'+$name+'_Test.lua')), $original.Replace('Readiness0066','Game'))
    $unit.Cases[('Game'+$name+'_Test')] = @{'$path'=(Join-Path $output ('Game'+$name+'_Test.lua'))}
}
$contractReview = [IO.File]::ReadAllText((Join-Path $output 'ContractReadiness_Test.lua'))
$unit.Cases.GameContractReadiness_Test = @{'$path'=(Join-Path $output 'ContractReadiness_Test.lua')}
$unit.Cases.Repair_Test = @{'$path'=(Join-Path $PSScriptRoot 'Repair_Test.lua')}
$hasLifecycle = Test-Path -LiteralPath (Join-Path $source 'PersistenceLifecycleService.lua')
if ($hasLifecycle) {
    $unit.PersistenceLifecycleService = @{'$path'=(Join-Path $source 'PersistenceLifecycleService.lua')}
    $unit.Cases.Lifecycle_Test = @{'$path'=(Join-Path $PSScriptRoot 'Lifecycle_Test.lua')}
}
# Keep the old negative-control assertion tied to the immutable old source.
$historical = New-GameTemplate (Join-Path $output 'MockPersistence.lua') $sentinel
$historical.ProfileService['$path'] = Join-Path $PSScriptRoot 'fixtures/ProfileService-ad42c30.lua'
$unit.HistoricalProductionTemplate = $historical
$targeted = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-recovery/ProfileService_Test.lua'))
$negative = 'Fixture.new(t, "ProductionTemplate")'
if ([regex]::Matches($targeted,[regex]::Escape($negative)).Count -ne 1) {throw 'Historical control changed'}
[IO.File]::WriteAllText((Join-Path $output 'ProfileService_Test.lua'),$targeted.Replace($negative,'Fixture.new(t, "HistoricalProductionTemplate")'))
$unit.Cases.ProfileService_Test = @{'$path'=(Join-Path $output 'ProfileService_Test.lua')}

$runnerPath = Join-Path $output 'RunUnitTest.lua'
$runner = [IO.File]::ReadAllText($runnerPath)
$groups = @('Accounting','RootReview','RecoveryGate','Repair','Lifecycle','GameContractPersistence','GameContractReadiness','GameClosure','GameReliability','GameProduction')
if (-not $hasLifecycle) {$groups = @($groups | Where-Object {$_ -ne 'Lifecycle'})}
$guard = 'or group == "Production", "unknown group")'
$newGuard = 'or group == "Production"' + (($groups | ForEach-Object { ' or group == "'+$_+'"' }) -join '') + ', "unknown group")'
if (-not $runner.Contains($guard)) {throw 'Runner guard changed'}
$runner = $runner.Replace($guard,$newGuard)
$registration = ''
foreach ($name in $groups) { $registration += "`t`t`tif group == `"$name`" then thisRun.group = `"$name`" require(script.Parent.Cases.$($name)_Test)(t) end`n" }
$seam = "`t`tend, debug.traceback)"
if ([regex]::Matches($runner,[regex]::Escape($seam)).Count -ne 1) {throw 'Runner registration changed'}
[IO.File]::WriteAllText($runnerPath,$runner.Replace($seam,$registration+$seam))
$project.name = 'SAN-00612-Game-Persistence'
$project | ConvertTo-Json -Depth 35 | Set-Content -LiteralPath $projectPath -Encoding utf8NoBOM
function Get-RepairInput($Node) {
    if ($Node -is [System.Collections.IDictionary]) { foreach ($key in $Node.Keys) { if ($key -eq '$path') {[string]$Node[$key]} else {Get-RepairInput $Node[$key]} } }
}
$inputs = @(Get-RepairInput $project.tree) + @($projectPath,$PSCommandPath)
@{sourceRoot=$source;files=@($inputs | Sort-Object -Unique | ForEach-Object {@{path=$_;sha256=(Get-FileHash -LiteralPath $_).Hash}})} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $output 'repair-manifest.json') -Encoding utf8NoBOM
& rojo build $projectPath --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) {throw 'Repair harness build failed'}
Write-Output (Join-Path $output 'Harness.rbxl')
