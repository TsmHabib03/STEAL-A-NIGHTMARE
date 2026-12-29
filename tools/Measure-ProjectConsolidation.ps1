param()
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$baseline = Get-Content -LiteralPath (Join-Path $root 'docs/evidence/assignment007-baseline.json') -Raw | ConvertFrom-Json
$reportPath = Join-Path $root 'docs/ASSIGNMENT_007_PROJECT_CONSOLIDATION_REPORT.md'
$storagePath = Join-Path $root 'docs/evidence/assignment007-storage.json'
$capturedAt = [DateTime]::UtcNow.ToString('o')
$external = @($baseline.files | Where-Object scope -eq 'External')
$externalBefore = [long](($external | Measure-Object bytes -Sum).Sum)
$externalAfter = [long](($external | ForEach-Object { (Get-Item -LiteralPath $_.path).Length } | Measure-Object -Sum).Sum)
$initialPaths = @{}
foreach ($file in $baseline.files | Where-Object scope -eq 'Workspace') { $initialPaths[$file.path] = $true }
# The report and storage output count toward their own measured total. Iterate
# until their serialized lengths stabilize, without excluding audit overhead.
for ($attempt = 0; $attempt -lt 8; $attempt++) {
    $files = @(Get-ChildItem -LiteralPath $root -Force -File -Recurse | Where-Object FullName -notlike "$root\.git\*")
    $afterBytes = [long](($files | Measure-Object Length -Sum).Sum)
    $added = @($files | Where-Object { -not $initialPaths.ContainsKey($_.FullName) } | Sort-Object FullName | ForEach-Object {
        [pscustomobject]@{path = $_.FullName.Substring($root.Length + 1).Replace('\','/'); bytes = $_.Length}
    })
    $storage = [ordered]@{
        capturedAtUtc = $capturedAt
        unit = 'Logical file bytes, not allocated disk space'
        workspaceExcludes = '.git'
        workspaceBeforeFiles = $baseline.workspaceFiles
        workspaceBeforeBytes = $baseline.workspaceBytes
        workspaceAfterFiles = $files.Count
        workspaceAfterBytes = $afterBytes
        externalFixedCohortFiles = $external.Count
        externalBeforeBytes = $externalBefore
        externalAfterBytes = $externalAfter
        combinedBeforeBytes = [long]$baseline.workspaceBytes + $externalBefore
        combinedAfterBytes = $afterBytes + $externalAfter
        workspaceByteDelta = $afterBytes - [long]$baseline.workspaceBytes
        removedFiles = 0
        removalSavingsBytes = 0
        preservedBinaryCopiesBytes = 5465770
        theoreticalDuplicateUpperBoundBytes = 16900655
        addedFiles = $added
    }
    $storage | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $storagePath -Encoding utf8NoBOM
    $table = @(
        '<!-- STORAGE_START -->',
        '| Scope | Before files | Before bytes | After files | After bytes |',
        '| --- | ---: | ---: | ---: | ---: |',
        "| Workspace excluding .git | $($baseline.workspaceFiles) | $($baseline.workspaceBytes) | $($files.Count) | $afterBytes |",
        "| External captured cohort | $($external.Count) | $externalBefore | $($external.Count) | $externalAfter |",
        "| Combined | $([int]$baseline.workspaceFiles + $external.Count) | $($storage.combinedBeforeBytes) | $($files.Count + $external.Count) | $($storage.combinedAfterBytes) |",
        '',
        "Measured at $capturedAt. Workspace growth is $($storage.workspaceByteDelta) bytes. Removed files 0. Deletion savings 0 bytes.",
        '<!-- STORAGE_END -->'
    ) -join "`n"
    $report = [IO.File]::ReadAllText($reportPath)
    $report = [regex]::Replace($report, '(?s)<!-- STORAGE_START -->.*?<!-- STORAGE_END -->', [System.Text.RegularExpressions.MatchEvaluator]{ param($match) $table })
    [IO.File]::WriteAllText($reportPath, $report, [Text.UTF8Encoding]::new($false))
    $observed = @(Get-ChildItem -LiteralPath $root -Force -File -Recurse | Where-Object FullName -notlike "$root\.git\*")
    $observedBytes = [long](($observed | Measure-Object Length -Sum).Sum)
    if ($observedBytes -eq $afterBytes -and $observed.Count -eq $files.Count) {
        [pscustomobject]@{workspaceBeforeBytes = $baseline.workspaceBytes; workspaceAfterBytes = $afterBytes; growthBytes = $storage.workspaceByteDelta; removalSavingsBytes = 0; addedFiles = $added.Count; stabilizationPasses = $attempt + 1} | ConvertTo-Json
        return
    }
}
throw 'Storage output did not stabilize. Inspect concurrently changing files before reporting totals'
