param(
    [string]$Baseline = (Join-Path $PSScriptRoot '../docs/evidence/assignment007-baseline.json')
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$baselineData = Get-Content -LiteralPath $Baseline -Raw | ConvertFrom-Json
$allowedChanges = @('README.md', 'docs/DECISION_LOG.md')
$results = @()
$preserved = 0
$externalPreserved = 0
foreach ($file in $baselineData.files) {
    if (-not $file.sha256) { continue }
    $exists = Test-Path -LiteralPath $file.path -PathType Leaf
    $hash = if ($exists) { (Get-FileHash -LiteralPath $file.path -Algorithm SHA256).Hash } else { $null }
    $allowed = $file.scope -eq 'Workspace' -and $file.relativePath -in $allowedChanges
    $passed = $exists -and ($hash -eq $file.sha256 -or $allowed)
    if ($passed -and -not $allowed) {
        if ($file.scope -eq 'Workspace') { $preserved++ } else { $externalPreserved++ }
    }
    $results += [pscustomobject]@{
        path = $file.path
        scope = $file.scope
        baselineSha256 = $file.sha256
        currentSha256 = $hash
        approvedDocumentationChange = $allowed
        passed = $passed
    }
}
Push-Location $root
try {
    $head = git rev-parse HEAD
    $staged = @(git diff --cached --name-only)
    $whitespace = @(git diff --check 2>&1 | ForEach-Object { "$_" })
    $whitespaceExit = $LASTEXITCODE
    $gitUnchanged = ($head -eq $baselineData.gitHead) -and
        ((Get-FileHash -LiteralPath '.git/config').Hash -eq $baselineData.gitConfigSha256) -and
        ((Get-FileHash -LiteralPath '.git/index').Hash -eq $baselineData.gitIndexSha256) -and
        $staged.Count -eq 0
    $pathsToRemainVisible = @(
        'src/server/ProfileService.lua',
        'Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl',
        'assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png',
        'assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png',
        'blender/exports/NM001_Tucklet_v003.fbx',
        'blender/exports/Nightmare_Egg_v001.fbx',
        'backups/assignment007-20261229/Economy-0061-Isolated.rbxl',
        'docs/evidence/assignment007-baseline.json',
        'tests/economy-recovery/ProfileService_Test.lua'
    )
    $ignoreTests = @(foreach ($path in $pathsToRemainVisible) {
        $null = git check-ignore --no-index -- $path
        [pscustomobject]@{path = $path; expectedIgnored = $false; passed = $LASTEXITCODE -eq 1}
    })
    foreach ($path in @('Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl.lock', 'scratch/probe.txt', 'scratch/__pycache__/probe.pyc')) {
        $null = git check-ignore --no-index -- $path
        $ignoreTests += [pscustomobject]@{path = $path; expectedIgnored = $true; passed = $LASTEXITCODE -eq 0}
    }
} finally { Pop-Location }
$manifest = Get-Content -LiteralPath (Join-Path $root 'backups/assignment007-20261229/preservation-manifest.json') -Raw | ConvertFrom-Json
$copyTests = @(foreach ($copy in $manifest) {
    [pscustomobject]@{path = $copy.preserved; passed = (Get-FileHash -LiteralPath $copy.preserved).Hash -eq $copy.sha256}
})
$jsonFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'docs/evidence') -Filter 'assignment007-*.json' -File)
$jsonTests = @(foreach ($file in $jsonFiles) {
    $null = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
    [pscustomobject]@{path = $file.Name; passed = $true}
})
$inventory = @(Import-Csv -LiteralPath (Join-Path $root 'docs/evidence/assignment007-inventory.csv'))
$inventoryPassed = $inventory.Count -eq $baselineData.files.Count
foreach ($row in $inventory) {
    foreach ($field in @('filename','path','bytes','lastWriteUtc','purpose','assignment','mainProjectReference','recommendedAction')) {
        if ([string]::IsNullOrWhiteSpace($row.$field)) { $inventoryPassed = $false }
    }
    if ($row.lastWriteUtc -notmatch '^\d{4}-\d{2}-\d{2}T.*Z$') { $inventoryPassed = $false }
}
$linkTests = @(foreach ($relative in @('README.md', 'docs/DECISION_LOG.md', 'docs/ASSIGNMENT_007_PROJECT_CONSOLIDATION_REPORT.md', 'backups/assignment007-20261229/README.md')) {
    $document = Join-Path $root $relative
    $content = [IO.File]::ReadAllText($document)
    foreach ($match in [regex]::Matches($content, '\[[^\]]*\]\(([^)]+)\)')) {
        $target = $match.Groups[1].Value
        if ($target -match '^(https?://|#|mailto:)') { continue }
        $target = [Uri]::UnescapeDataString(($target -split '#')[0])
        $resolved = [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetDirectoryName($document)) $target))
        [pscustomobject]@{document = $relative; target = $target; passed = Test-Path -LiteralPath $resolved}
    }
})
$failures = @($results | Where-Object { -not $_.passed }) +
    @($ignoreTests | Where-Object { -not $_.passed }) + @($copyTests | Where-Object { -not $_.passed }) +
    @($linkTests | Where-Object { -not $_.passed })
$passed = $failures.Count -eq 0 -and $gitUnchanged -and $whitespaceExit -eq 0 -and $inventoryPassed
$verification = [ordered]@{
    verifiedAtUtc = [DateTime]::UtcNow.ToString('o')
    passed = $passed
    preservedWorkspaceFiles = $preserved
    preservedExternalFiles = $externalPreserved
    approvedDocumentationChanges = $allowedChanges
    lifecycleLockFilesNotHashed = @($baselineData.files | Where-Object { -not $_.sha256 }).Count
    gitHeadConfigIndexAndStagingUnchanged = $gitUnchanged
    gitDiffCheckExit = $whitespaceExit
    gitDiffCheckOutput = $whitespace
    inventoryRows = $inventory.Count
    inventorySchemaAndUtcPassed = $inventoryPassed
    ignoreTests = $ignoreTests
    copyTests = $copyTests
    jsonTests = $jsonTests
    linkTests = $linkTests
    files = $results
    failures = $failures
}
$verification | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath (Join-Path $root 'docs/evidence/assignment007-verification.json') -Encoding utf8NoBOM
[pscustomobject]@{
    passed = $passed
    preservedWorkspaceFiles = $preserved
    preservedExternalFiles = $externalPreserved
    inventoryRows = $inventory.Count
    gitUnchanged = $gitUnchanged
    ignoreCases = $ignoreTests.Count
    preservationCopies = $copyTests.Count
    documentationLinks = $linkTests.Count
    failures = $failures.Count
} | ConvertTo-Json
if (-not $passed) { throw 'Consolidation verification failed, inspect assignment007-verification.json' }
