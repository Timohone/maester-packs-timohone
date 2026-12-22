<#
.SYNOPSIS
    The pack checks CI runs, for every pack (every folder with a maester-pack.json): Test-MtPack must report the pack
    valid, with Low risk and no findings, and every framework file under <pack>/tests/frameworks must be
    byte-identical to the published catalogue of swiss-controls.

.PARAMETER FrameworkSource
    Where the published framework files are: an https URL (the default) or a local folder, such as a checkout of
    swiss-controls before the catalogue is on its main branch. Each file is looked up by its name.

.EXAMPLE
    ./tools/Test-Pack.ps1

.EXAMPLE
    ./tools/Test-Pack.ps1 -FrameworkSource ../swiss-controls/dist/maester
#>
[CmdletBinding()]
param(
    [string] $FrameworkSource = 'https://raw.githubusercontent.com/Timohone/swiss-controls/main/dist/maester'
)

$ErrorActionPreference = 'Stop'
Import-Module Maester -MinimumVersion 3.1

$root = Split-Path -Parent $PSScriptRoot
$packs = @(Get-ChildItem -Path (Join-Path $root '*/maester-pack.json') | ForEach-Object Directory)
$problems = [System.Collections.Generic.List[string]]::new()
if ($packs.Count -eq 0) { $problems.Add('No pack found (no */maester-pack.json).') }

foreach ($pack in $packs) {
    $result = Test-MtPack $pack.FullName
    $result | Format-List Id, Version, IsValid, Risk, Errors, Warnings, Findings, TestIds | Out-String | Write-Host
    if (-not $result.IsValid) { $problems.Add("$($pack.Name): Test-MtPack: not valid: $($result.Errors -join '; ')") }
    if ($result.Risk -ne 'Low') { $problems.Add("$($pack.Name): Test-MtPack: risk is $($result.Risk), not Low.") }
    if (@($result.Findings).Count -gt 0) { $problems.Add("$($pack.Name): Test-MtPack: $(@($result.Findings).Count) finding(s): $($result.Findings | Out-String)") }

    $frameworks = @(Get-ChildItem -LiteralPath (Join-Path $pack.FullName 'tests/frameworks') -Filter *.json -File -ErrorAction SilentlyContinue)
    if ($frameworks.Count -eq 0) { $problems.Add("$($pack.Name): no framework file under tests/frameworks.") }
    foreach ($local in $frameworks) {
        $source = if ($FrameworkSource -match '^https?://') { "$($FrameworkSource.TrimEnd('/'))/$($local.Name)" } else { Join-Path $FrameworkSource $local.Name }
        if ($source -match '^https?://') {
            $published = Join-Path ([System.IO.Path]::GetTempPath()) "$($local.BaseName).$([guid]::NewGuid()).json"
            try {
                # Fails the script when the file cannot be downloaded, so a missing network never passes the check.
                Invoke-WebRequest -Uri $source -OutFile $published -UseBasicParsing
                $publishedBytes = [System.IO.File]::ReadAllBytes($published)
            } finally {
                Remove-Item -LiteralPath $published -ErrorAction SilentlyContinue
            }
        } else {
            $publishedBytes = [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $source).Path)
        }
        if ([System.Linq.Enumerable]::SequenceEqual([System.IO.File]::ReadAllBytes($local.FullName), $publishedBytes)) {
            Write-Host "Framework file $($pack.Name)/tests/frameworks/$($local.Name) matches $source."
        } else {
            $problems.Add("Framework file $($pack.Name)/tests/frameworks/$($local.Name) differs from $source. Copy the published file.")
        }
    }
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Error $_ -ErrorAction Continue }
    exit 1
}
Write-Host "The checks of $($packs.Count) pack(s) passed."
