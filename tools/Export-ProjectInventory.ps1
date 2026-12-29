param(
    [string]$Baseline = (Join-Path $PSScriptRoot '../docs/evidence/assignment007-baseline.json')
)
$ErrorActionPreference = 'Stop'
$baselineData = Get-Content -LiteralPath $Baseline -Raw | ConvertFrom-Json
$root = $baselineData.workspaceRoot
$output = Join-Path $root 'docs/evidence'
# This exports a captured inventory. It never opens Studio or changes inventoried files.
$textFiles = @($baselineData.files | Where-Object {
    $_.scope -eq 'Workspace' -and $_.path -match '\.(md|lua|json|ps1|py)$'
})
$texts = @{}
foreach ($file in $textFiles) { $texts[$file.relativePath] = [IO.File]::ReadAllText($file.path) }
$rows = foreach ($file in $baselineData.files) {
    $name = [IO.Path]::GetFileName($file.path)
    $references = @($texts.Keys | Where-Object {
        $_ -ne $file.relativePath -and $texts[$_].IndexOf($name, [StringComparison]::OrdinalIgnoreCase) -ge 0
    } | Sort-Object)
    $assignment = 'Project history or shared tooling'
    $purpose = 'Existing project material, preserve context'
    $action = 'Retain, existing work'
    $mainReference = 'No static dependency conclusion. Embedded scene references unverified'
    switch -Regex ($file.path) {
        'UNIFIED-FULLMAP\.rbxl$' {
            $assignment = '006 and 007'
            $purpose = 'Authoritative playable baseline named in Assignment 007'
            $action = 'Protect, no save, sync, move or integration'
            $mainReference = 'The named baseline itself, not mapped by root Rojo'
            break
        }
        'Economy-0061-Isolated_AutoRecovery' {
            $assignment = '006.1 and 007'
            $purpose = 'Newer auto-recovery state, correctness unverified'
            $action = 'Retain original and make verified recovery copy outside AutoSaves'
            break
        }
        'Economy-0061-Isolated\.rbxl$' {
            $assignment = '006.1 and 007'
            $purpose = 'Owner-identified latest working economy test place, currently open'
            $action = 'Retain original and make verified copy outside Temp, no promotion'
            break
        }
        '\.lock$' {
            $purpose = 'Studio lifecycle lock, activity and ownership may be uncertain'
            $action = 'Retain, ignore in Git, do not infer staleness or delete'
            break
        }
        'Dreamyard-006_2-QA|Assignment006_2' {
            $assignment = '006.2 and 006.2R'
            $purpose = 'Visual QA copy or evidence, live Edit divergence documented'
            $action = 'Protect disk and live session, no save or replacement'
            break
        }
        'Assignment006-Isolated|SAN-0061|economy-(harness|recovery|readiness)|assignment0061' {
            $assignment = '006.1, H, I or J, see containing path and report'
            $purpose = 'Isolated proposal, harness, generated input or reproducibility evidence'
            $action = 'Retain, production integration blocked by J review'
            break
        }
        '005\.1-Collision|0052-Audit' {
            $assignment = '005.1 and 005.2'
            $purpose = 'Collision snapshot or performance/import audit recovery material'
            $action = 'Retain snapshot and audit material, duplicate bytes do not prove dispensability'
            break
        }
        '005-Isolated|Dreamyard005-' {
            $assignment = '005'
            $purpose = 'Environment integration snapshot or reopen/check evidence'
            $action = 'Retain, preserve environment recovery history'
            break
        }
        '006-Egg-Tucklet|SAN-006-|Rojo006|FD006' {
            $assignment = '006'
            $purpose = 'Asset integration snapshot, composition or merge verification material'
            $action = 'Retain, preserve integration evidence'
            break
        }
        'Tucklet.*(\.blend|\.fbx|\.png|\.rbxl)|tucklet-v003-import' {
            $assignment = '001 to 006 asset work, see versioned path'
            $purpose = 'Tucklet source, export, atlas, import fixture or historical snapshot'
            $action = 'Retain, v003 approved assets protected, earlier versions preserve provenance'
            break
        }
        'Nightmare_Egg|Egg_Asset' {
            $assignment = '004 to 006 asset work'
            $purpose = 'Nightmare Egg source, export, atlas or historical evidence'
            $action = 'Retain, approved v001 and its import dependencies protected'
            break
        }
        'Prototype-|Place1\.rbxl|san-(003|prototype|final|security)|steal-nightmare' {
            $assignment = 'Prototype 001, Milestones 002 to 003.2, verify individual report'
            $purpose = 'Historical milestone, source-check composition or backup, not current baseline'
            $action = 'Retain, historical recovery and reproducibility role'
            break
        }
        'AutoSaves' {
            $purpose = 'Studio archived recovery, project association uncertain for Template name'
            $action = 'Retain, no empty-baseplate or disposable finding'
            break
        }
        '\\src\\' {
            $purpose = 'Production Luau owned by root Rojo mapping'
            $action = 'Protect, no production modifications'
            $mainReference = 'Mapped by default.project.json'
            break
        }
        '\\blender\\' {
            $purpose = 'Authored scene, procedural source, export or review material'
            $action = 'Retain, dependencies and recovery must remain available'
            break
        }
        '\\docs\\|\\references\\' {
            $purpose = 'Project documentation, decision history, research or evidence'
            $action = 'Retain, protected project record'
            break
        }
    }
    [pscustomobject]@{
        filename = $name
        path = $file.path
        relativePath = $file.relativePath
        scope = $file.scope
        bytes = $file.bytes
        lastWriteUtc = ([DateTime]$file.lastWriteUtc).ToUniversalTime().ToString('o')
        sha256 = $file.sha256
        hashStatus = $file.hashStatus
        purpose = $purpose
        assignment = $assignment
        mainProjectReference = $mainReference
        staticReferenceCount = $references.Count
        staticReferences = $references -join ' | '
        recommendedAction = $action
    }
}
$rows | Export-Csv -LiteralPath (Join-Path $output 'assignment007-inventory.csv') -NoTypeInformation -Encoding utf8NoBOM
$places = @($rows | Where-Object path -match '\.rbxl(x)?(\.lock)?$')
$places | Export-Csv -LiteralPath (Join-Path $output 'assignment007-places.csv') -NoTypeInformation -Encoding utf8NoBOM
$duplicates = @($rows | Where-Object sha256 | Group-Object sha256 | Where-Object Count -gt 1 | ForEach-Object {
    [pscustomobject]@{
        sha256 = $_.Name
        count = $_.Count
        bytesPerCopy = $_.Group[0].bytes
        theoreticalRedundantBytes = [long]$_.Group[0].bytes * ($_.Count - 1)
        paths = @($_.Group.path)
        action = 'Retain all. Hash equality alone does not establish safe deletion'
    }
})
$duplicates | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $output 'assignment007-duplicates.json') -Encoding utf8NoBOM
$lines = @('# Assignment 007 place inventory', '',
    'Captured paths and UTC modification times come from the initial baseline. Sizes are logical file bytes.', '',
    'The companion CSV includes SHA-256, assignment association, references and every recommended action. A textual mention does not prove a runtime dependency. Missing mentions do not prove that deletion is safe.', '',
    '| Path | Bytes | Modified UTC | Purpose | Recommended action |',
    '| --- | ---: | --- | --- | --- |')
foreach ($p in $places) {
    $lines += '| `' + $p.path + '` | ' + $p.bytes + ' | ' + $p.lastWriteUtc + ' | ' + $p.purpose + ' | ' + $p.recommendedAction + ' |'
}
$lines | Set-Content -LiteralPath (Join-Path $output 'assignment007-places.md') -Encoding utf8NoBOM
[pscustomobject]@{
    inventoriedFiles = @($rows).Count
    placesAndLocks = $places.Count
    duplicateGroups = $duplicates.Count
    theoreticalRedundantBytes = ($duplicates | Measure-Object theoreticalRedundantBytes -Sum).Sum
    deletionsApprovedByThisInventory = 0
} | ConvertTo-Json
