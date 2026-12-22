<#
.SYNOPSIS
    Copies the helpers in shared/helpers (subfolders included) into the helpers folder of every pack (every folder with a
    maester-pack.json), overwriting them. shared/helpers is the only place to edit a helper.

.PARAMETER Check
    Change nothing: list every pack helper that differs from shared/helpers, is missing, or has no counterpart
    there, and exit 1 if there is any.

.EXAMPLE
    ./tools/Sync-Helpers.ps1

.EXAMPLE
    ./tools/Sync-Helpers.ps1 -Check
#>
[CmdletBinding()]
param([switch] $Check)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$sharedRoot = Join-Path $root 'shared/helpers'
# Paths relative to the helpers folder, with / as separator, so files in subfolders are compared too.
function Get-RelativeFile([string] $Folder) {
    if (-not (Test-Path -LiteralPath $Folder)) { return @() }
    @(Get-ChildItem -LiteralPath $Folder -File -Recurse | ForEach-Object { [System.IO.Path]::GetRelativePath($Folder, $_.FullName) -replace '\\', '/' })
}
$shared = @(Get-RelativeFile $sharedRoot)
$packs = @(Get-ChildItem -Path (Join-Path $root '*/maester-pack.json') | ForEach-Object Directory)
if ($shared.Count -eq 0 -or $packs.Count -eq 0) { throw 'No shared helpers or no packs found.' }

$differences = [System.Collections.Generic.List[string]]::new()
foreach ($pack in $packs) {
    $target = Join-Path $pack.FullName 'helpers'
    if (-not $Check) {
        if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
        Copy-Item -LiteralPath $sharedRoot -Destination $target -Recurse
        continue
    }
    foreach ($file in $shared) {
        $copy = Join-Path $target $file
        if (-not (Test-Path -LiteralPath $copy -PathType Leaf)) { $differences.Add("$($pack.Name)/helpers/$file is missing."); continue }
        $same = [System.Linq.Enumerable]::SequenceEqual([System.IO.File]::ReadAllBytes((Join-Path $sharedRoot $file)), [System.IO.File]::ReadAllBytes($copy))
        if (-not $same) { $differences.Add("$($pack.Name)/helpers/$file differs from shared/helpers.") }
    }
    foreach ($extra in Get-RelativeFile $target | Where-Object { $_ -notin $shared }) {
        $differences.Add("$($pack.Name)/helpers/$extra is not in shared/helpers.")
    }
}

if ($differences.Count) {
    $differences | ForEach-Object { Write-Host $_ }
    Write-Host 'Run ./tools/Sync-Helpers.ps1 to copy shared/helpers into every pack.'
    exit 1
}
if ($Check) { Write-Host "The helpers of $($packs.Count) pack(s) match shared/helpers." }
else { Write-Host "Copied $($shared.Count) helper(s) into $($packs.Count) pack(s)." }
