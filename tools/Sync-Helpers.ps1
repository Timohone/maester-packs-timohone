<#
.SYNOPSIS
    Copies the helpers in shared/helpers into the helpers folder of every pack (every folder with a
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
$shared = @(Get-ChildItem -LiteralPath (Join-Path $root 'shared/helpers') -File)
$packs = @(Get-ChildItem -Path (Join-Path $root '*/maester-pack.json') | ForEach-Object Directory)
if ($shared.Count -eq 0 -or $packs.Count -eq 0) { throw 'No shared helpers or no packs found.' }

$differences = [System.Collections.Generic.List[string]]::new()
foreach ($pack in $packs) {
    $target = Join-Path $pack.FullName 'helpers'
    if (-not $Check) {
        $null = New-Item -ItemType Directory -Path $target -Force
        Get-ChildItem -LiteralPath $target -File | Where-Object Name -NotIn $shared.Name | Remove-Item
        $shared | Copy-Item -Destination $target -Force
        continue
    }
    foreach ($file in $shared) {
        $copy = Join-Path $target $file.Name
        if (-not (Test-Path -LiteralPath $copy)) { $differences.Add("$($pack.Name)/helpers/$($file.Name) is missing."); continue }
        $same = [System.Linq.Enumerable]::SequenceEqual([System.IO.File]::ReadAllBytes($file.FullName), [System.IO.File]::ReadAllBytes($copy))
        if (-not $same) { $differences.Add("$($pack.Name)/helpers/$($file.Name) differs from shared/helpers.") }
    }
    if (Test-Path -LiteralPath $target) {
        foreach ($extra in Get-ChildItem -LiteralPath $target -File | Where-Object Name -NotIn $shared.Name) {
            $differences.Add("$($pack.Name)/helpers/$($extra.Name) is not in shared/helpers.")
        }
    }
}

if ($differences.Count) {
    $differences | ForEach-Object { Write-Host $_ }
    Write-Host 'Run ./tools/Sync-Helpers.ps1 to copy shared/helpers into every pack.'
    exit 1
}
if ($Check) { Write-Host "The helpers of $($packs.Count) pack(s) match shared/helpers." }
else { Write-Host "Copied $($shared.Count) helper(s) into $($packs.Count) pack(s)." }
