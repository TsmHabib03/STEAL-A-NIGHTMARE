param([string]$OutputRoot = (Join-Path $env:TEMP ('SAN-0061J-' + [guid]::NewGuid().ToString('N'))))
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (Test-Path -LiteralPath $OutputRoot) { throw 'OutputRoot must be a new directory' }
$output = [IO.Path]::GetFullPath($OutputRoot)
New-Item -ItemType Directory -Path $output | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
function Write-ReviewFile([string]$Name, [string]$Content) {
    [IO.File]::WriteAllText((Join-Path $output $Name), $Content, $utf8)
}
$subject = Join-Path $repository 'Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua'
$realMock = Join-Path $repository 'src/server/MockPersistence.lua'
$native = Join-Path $repository 'src/server/DataStoreAdapter.lua'
$nativeSource = [IO.File]::ReadAllText($native)
$seam = 'local store: any = nil'
if ([regex]::Matches($nativeSource, [regex]::Escape($seam)).Count -ne 1) { throw 'Native adapter seam changed' }
# Only this test copy changes. Prefilling store makes the original Connect return
# before obtaining DataStoreService. All three adapter callback bodies stay intact.
Write-ReviewFile 'NativeAdapter.lua' ($nativeSource.Replace($seam, 'local store: any = require(script.Parent.FakeStore).instance'))
Write-ReviewFile 'NativeWrapper.lua' @'
local store = require(script.Parent.FakeStore).instance
local adapter = require(script.Parent.DataStoreAdapter).new("REVIEW_DO_NOT_CONNECT", "Review_", 120)
adapter.reviewStore = store
function adapter:record(userId) return store:record("Review_" .. tostring(userId)) end
function adapter:diagnostics() return store:diagnostics() end
return adapter
'@
Write-ReviewFile 'BarrierWrapper.lua' 'return require(script.Parent.Parent.BarrierAdapter).new()'
Write-ReviewFile 'Sentinel.lua' 'return {new = function() error("Real DataStore forbidden in J review") end}'
Write-ReviewFile 'StorageConfig.lua' 'return table.freeze({Adapter="Mock",LeaseSeconds=120,SaveDebounceSeconds=0.05,CheckpointSeconds=1000000000,RetryLimit=4,RetryBaseSeconds=0.01,QueueTimeoutSeconds=1})'
$runner = [IO.File]::ReadAllText((Join-Path $repository 'tests/economy-recovery/RunUnitTest.lua'))
$runner = $runner.Replace('Original21', 'Review').Replace('Targeted', 'Unused').Replace('Cases.ProfileService_Test', 'Cases.Review_Test')
Write-ReviewFile 'RunUnitTest.lua' $runner
Write-ReviewFile 'Noop.lua' 'return function(_t) end'
Write-ReviewFile 'UnitTestRunner.server.lua' 'require(game.ServerStorage.UnitTest.RunUnitTest).start(nil,"Review")'
function New-ReviewTemplate([string]$AdapterPath, [string]$DataStorePath) {
    return @{
        '$className' = 'Folder'
        ProfileService = @{'$path' = $subject}
        MockPersistence = @{'$path' = $AdapterPath}
        DataStoreAdapter = @{'$path' = $DataStorePath}
        StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    }
}
$nativeTemplate = New-ReviewTemplate (Join-Path $output 'NativeWrapper.lua') (Join-Path $output 'NativeAdapter.lua')
$nativeTemplate.FakeStore = @{'$path' = (Join-Path $PSScriptRoot 'FakeStore.lua')}
$unit = @{
    '$className' = 'Folder'
    RunUnitTest = @{'$path' = (Join-Path $output 'RunUnitTest.lua')}
    Fixture = @{'$path' = (Join-Path $repository 'tests/economy-recovery/Fixture.lua')}
    BarrierAdapter = @{'$path' = (Join-Path $repository 'tests/economy-recovery/BarrierAdapter.lua')}
    ProposalTemplate = (New-ReviewTemplate (Join-Path $output 'BarrierWrapper.lua') (Join-Path $output 'Sentinel.lua'))
    RealMockTemplate = (New-ReviewTemplate $realMock (Join-Path $output 'Sentinel.lua'))
    NativeTemplate = $nativeTemplate
    Cases = @{'$className' = 'Folder'; Review_Test = @{'$path' = (Join-Path $PSScriptRoot 'Review_Test.lua')}; TransactionRecovery_Test = @{'$path' = (Join-Path $output 'Noop.lua')}}
}
$project = @{name='SAN-0061J-Readiness';tree=@{
    '$className'='DataModel'
    Players=@{'$className'='Players';'$properties'=@{CharacterAutoLoads=$false}}
    ReplicatedStorage=@{'$className'='ReplicatedStorage';NightmareShared=@{'$className'='Folder';GameConfig=@{'$path'=(Join-Path $repository 'src/shared/GameConfig.lua')}}}
    ServerStorage=@{'$className'='ServerStorage';UnitTest=$unit}
    ServerScriptService=@{'$className'='ServerScriptService';UnitTestRunner=@{'$path'=(Join-Path $output 'UnitTestRunner.server.lua');'$properties'=@{Disabled=$true}}}
}}
Write-ReviewFile 'harness.project.json' ($project | ConvertTo-Json -Depth 20)
$inputs = @($subject,$realMock,$native,(Join-Path $repository 'src/shared/GameConfig.lua'),(Join-Path $repository 'tests/economy-recovery/Fixture.lua'),(Join-Path $repository 'tests/economy-recovery/BarrierAdapter.lua'),(Join-Path $repository 'tests/economy-recovery/RunUnitTest.lua')) + @(Get-ChildItem -LiteralPath $PSScriptRoot -File | ForEach-Object FullName) + @(Get-ChildItem -LiteralPath $output -File | ForEach-Object FullName)
$manifest = [ordered]@{builtAt=(Get-Date -Format o);output=$output;seam='Prefill store in generated DataStoreAdapter copy with FakeStore.instance. No real storage service.';files=@($inputs | Sort-Object -Unique | ForEach-Object {$h=Get-FileHash -LiteralPath $_ -Algorithm SHA256;@{path=$_;sha256=$h.Hash}})}
Write-ReviewFile 'manifest.json' ($manifest | ConvertTo-Json -Depth 10)
& rojo build (Join-Path $output 'harness.project.json') --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw 'Rojo review build failed' }
Write-Output (Join-Path $output 'Harness.rbxl')
