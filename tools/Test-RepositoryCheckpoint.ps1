param(
    [string]$RestoreRoot,
    [switch]$RequireCleanup,
    [switch]$RequireCleanWorkingTree
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$baseline = Get-Content -LiteralPath (Join-Path $root 'docs/evidence/assignment0071-baseline.json') -Raw | ConvertFrom-Json
$approvedEdits = @('.gitignore', 'README.md', 'docs/DECISION_LOG.md')
$results = @()
foreach ($file in $baseline.files) {
    if (-not $file.sha256 -or $file.path -in $approvedEdits) { continue }
    $path = Join-Path $root $file.path
    $hash = if (Test-Path -LiteralPath $path -PathType Leaf) { (Get-FileHash -LiteralPath $path).Hash } else { $null }
    $results += [pscustomobject]@{check = 'Preserved input'; path = $file.path; passed = $hash -eq $file.sha256}
}
Push-Location $root
try {
    $branch = git branch --show-current
    $head = git rev-parse HEAD
    $origin = git remote get-url origin
    $results += [pscustomobject]@{check = 'Original remote retained'; path = $origin; passed = $origin -eq $baseline.remote}
    $upstream = git rev-parse --abbrev-ref --symbolic-full-name '@{u}'
    $remote = @(git ls-remote origin refs/heads/main)
    if ($LASTEXITCODE -ne 0 -or $remote.Count -ne 1) { throw 'Cannot verify remote main' }
    $remoteHead = ($remote[0] -split '\s+')[0]
    $null = git merge-base --is-ancestor $baseline.head HEAD
    $results += [pscustomobject]@{check = 'Original history retained'; path = $baseline.head; passed = $LASTEXITCODE -eq 0}
    $results += [pscustomobject]@{check = 'Main branch'; path = $branch; passed = $branch -eq 'main'}
    $results += [pscustomobject]@{check = 'Upstream'; path = $upstream; passed = $upstream -eq 'origin/main'}
    $results += [pscustomobject]@{check = 'Remote equality'; path = $remoteHead; passed = $head -eq $remoteHead}
    $tracked = @(git ls-files)
    $untracked = @(git ls-files --others --exclude-standard -- src assets blender backups tests)
    $results += [pscustomobject]@{check = 'No untracked implementation/assets'; path = 'src/assets/blender/backups/tests'; passed = $untracked.Count -eq 0}
    $status = @(git status --porcelain=v1)
    if ($RequireCleanWorkingTree) {
        $results += [pscustomobject]@{check = 'Clean worktree'; path = $root; passed = $status.Count -eq 0}
    }
    foreach ($path in @('src/server/ProfileService.lua', 'Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl',
        'blender/models/NM001_Tucklet_v003.blend', 'blender/exports/NM001_Tucklet_v003.fbx',
        'blender/models/Nightmare_Egg_v001.blend', 'blender/exports/Nightmare_Egg_v001.fbx',
        'assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png',
        'assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png',
        'backups/assignment007-20261229/Economy-0061-Isolated.rbxl',
        'backups/assignment007-20261229/Economy-0061-Isolated_AutoRecovery_0.rbxl')) {
        $null = git check-ignore --no-index -- $path
        $visible = $LASTEXITCODE -eq 1
        $results += [pscustomobject]@{check = 'Essential input tracked and visible'; path = $path; passed = $visible -and $path -in $tracked}
    }
    foreach ($path in @('.env', '.env.development', 'local/config.json', 'scratch/temporary.rbxl',
        'Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl.lock')) {
        $null = git check-ignore --no-index -- $path
        $results += [pscustomobject]@{check = 'Local-only input ignored'; path = $path; passed = $LASTEXITCODE -eq 0}
    }
    if ($RestoreRoot) {
        $restore = (Resolve-Path -LiteralPath $RestoreRoot).Path
        foreach ($path in $tracked) {
            $a = Join-Path $root $path
            $b = Join-Path $restore $path
            $matches = (Test-Path -LiteralPath $b -PathType Leaf) -and
                (Get-FileHash -LiteralPath $a).Hash -eq (Get-FileHash -LiteralPath $b).Hash
            $results += [pscustomobject]@{check = 'Fresh clone exact bytes'; path = $path; passed = $matches}
        }
        $restoreHead = git -C $restore rev-parse HEAD
        $restoreStatus = @(git -C $restore status --porcelain=v1)
        $results += [pscustomobject]@{check = 'Clone revision and clean state'; path = $restore; passed = $restoreHead -eq $head -and $restoreStatus.Count -eq 0}
    }
} finally { Pop-Location }
$copies = Get-Content -LiteralPath (Join-Path $root 'backups/assignment007-20261229/preservation-manifest.json') -Raw | ConvertFrom-Json
foreach ($copy in $copies) {
    # The old manifest's absolute paths are historical. Resolve the filename in
    # this checkout so the check also works after a clean clone on another host.
    $path = Join-Path $root ('backups/assignment007-20261229/' + ($copy.preserved -split '[\\/]')[-1])
    $results += [pscustomobject]@{check = 'Economy backup manifest'; path = $path; passed = (Get-FileHash -LiteralPath $path).Hash -eq $copy.sha256}
}
if ($RequireCleanup) {
    $cleanup = Get-Content -LiteralPath (Join-Path $root 'docs/evidence/assignment0071-cleanup.json') -Raw | ConvertFrom-Json
    foreach ($file in $cleanup.candidates) {
        $survivor = Join-Path $root $file.survivor
        $results += [pscustomobject]@{check = 'Duplicate removed and replacement intact'; path = $file.path; passed = -not (Test-Path -LiteralPath $file.path) -and (Get-FileHash -LiteralPath $survivor).Hash -eq $file.sha256}
    }
}
$failures = @($results | Where-Object { -not $_.passed })
[ordered]@{
    passed = $failures.Count -eq 0
    localHead = $head
    remoteHead = $remoteHead
    branch = $branch
    upstream = $upstream
    trackedFiles = $tracked.Count
    checks = $results.Count
    failures = $failures
    results = $results
} | ConvertTo-Json -Depth 5
if ($failures.Count -gt 0) { throw 'Checkpoint verification failed' }
