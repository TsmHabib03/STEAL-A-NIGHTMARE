param([string]$OutputRoot = (Join-Path $env:TEMP ("SAN-0061I-" + [guid]::NewGuid().ToString("N"))))
$ErrorActionPreference = "Stop"
$repository = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
if (Test-Path -LiteralPath $OutputRoot) { throw "OutputRoot must be a new directory" }
$output = [System.IO.Path]::GetFullPath($OutputRoot)
New-Item -ItemType Directory -Path $output | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Write-HarnessFile([string]$Name, [string]$Content) {
    [System.IO.File]::WriteAllText((Join-Path $output $Name), $Content, $utf8)
}
Write-HarnessFile "MockPersistence.lua" 'return require(script.Parent.Parent.BarrierAdapter).new()'
Write-HarnessFile "DataStoreAdapter.lua" 'return {new = function() error("DataStore forbidden in Assignment 006.1R-I") end}'
Write-HarnessFile "StorageConfig.lua" 'return table.freeze({Adapter="Mock", LeaseSeconds=120, SaveDebounceSeconds=0.05, CheckpointSeconds=1000000000, RetryLimit=4, RetryBaseSeconds=0.01, QueueTimeoutSeconds=1})'
function New-HarnessTemplate([string]$ProfilePath, [string]$AdapterPath) {
    return @{
        '$className' = 'Folder'
        ProfileService = @{'$path' = $ProfilePath}
        MockPersistence = @{'$path' = $AdapterPath}
        DataStoreAdapter = @{'$path' = (Join-Path $output 'DataStoreAdapter.lua')}
        StorageConfig = @{'$path' = (Join-Path $output 'StorageConfig.lua')}
    }
}
$proposal = Join-Path $repository 'Assignment006-Isolated/Recovery0061I/src/server/ProfileService.lua'
$production = Join-Path $repository 'src/server/ProfileService.lua'
$legacy = Join-Path $repository 'Assignment006-Isolated/src/server/MockPersistence.lua'
$unitTest = @{
    '$className' = 'Folder'
    RunUnitTest = @{'$path' = (Join-Path $PSScriptRoot 'RunUnitTest.lua')}
    BarrierAdapter = @{'$path' = (Join-Path $PSScriptRoot 'BarrierAdapter.lua')}
    Fixture = @{'$path' = (Join-Path $PSScriptRoot 'Fixture.lua')}
    Cases = @{'$className' = 'Folder'; ProfileService_Test = @{'$path' = (Join-Path $PSScriptRoot 'ProfileService_Test.lua')}; TransactionRecovery_Test = @{'$path' = (Join-Path $PSScriptRoot 'TransactionRecovery_Test.lua')}}
    ProposalTemplate = (New-HarnessTemplate $proposal (Join-Path $output 'MockPersistence.lua'))
    ProductionTemplate = (New-HarnessTemplate $production (Join-Path $output 'MockPersistence.lua'))
}
Write-HarnessFile 'UnitTestRunner.server.lua' 'require(game.ServerStorage.UnitTest.RunUnitTest).start()'
$project = @{
    name = 'SAN-Assignment-0061I-Harness'
    tree = @{
        '$className' = 'DataModel'
        Players = @{'$className' = 'Players'; '$properties' = @{CharacterAutoLoads = $false}}
        ReplicatedStorage = @{'$className' = 'ReplicatedStorage'; NightmareShared = @{'$className' = 'Folder'; GameConfig = @{'$path' = (Join-Path $repository 'Assignment006-Isolated/src/shared/GameConfig.lua')}}}
        ServerStorage = @{'$className' = 'ServerStorage'; UnitTest = $unitTest}
        ServerScriptService = @{'$className' = 'ServerScriptService'; UnitTestRunner = @{'$path' = (Join-Path $output 'UnitTestRunner.server.lua'); '$properties' = @{Disabled = $true}}}
    }
}
Write-HarnessFile 'harness.project.json' ($project | ConvertTo-Json -Depth 20)
$manifest = @{
    builtAt = (Get-Date -Format o)
    output = $output
    subjectFiles = @($proposal, $production, $legacy) + @(Get-ChildItem -LiteralPath $PSScriptRoot -File | ForEach-Object FullName) | ForEach-Object {
        $hash = Get-FileHash -LiteralPath $_ -Algorithm SHA256
        @{path = $hash.Path; sha256 = $hash.Hash}
    }
}
Write-HarnessFile 'manifest.json' ($manifest | ConvertTo-Json -Depth 10)
& rojo build (Join-Path $output 'harness.project.json') --output (Join-Path $output 'Harness.rbxl')
if ($LASTEXITCODE -ne 0) { throw "Rojo build failed" }
Write-Output (Join-Path $output 'Harness.rbxl')
