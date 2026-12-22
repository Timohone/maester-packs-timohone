<#
.SYNOPSIS
    The pack checks CI runs: Test-MtPack must report the pack valid, with Low risk and no findings, and the framework
    file must be byte-identical to the published catalogue of swiss-controls.

.PARAMETER FrameworkSource
    Where the published framework file is: an https URL (the default) or a local path, such as a checkout of
    swiss-controls before the catalogue is on its main branch.

.EXAMPLE
    ./tools/Test-Pack.ps1

.EXAMPLE
    ./tools/Test-Pack.ps1 -FrameworkSource ../swiss-controls/dist/maester/ch-ikt-ms.json
#>
[CmdletBinding()]
param(
    [string] $FrameworkSource = 'https://raw.githubusercontent.com/Timohone/swiss-controls/main/dist/maester/ch-ikt-ms.json'
)

$ErrorActionPreference = 'Stop'
Import-Module Maester -MinimumVersion 3.1

$packPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'ikt-ms'
$problems = [System.Collections.Generic.List[string]]::new()

$result = Test-MtPack $packPath
$result | Format-List Id, Version, IsValid, Risk, Errors, Warnings, Findings, TestIds | Out-String | Write-Host
if (-not $result.IsValid) { $problems.Add("Test-MtPack: not valid: $($result.Errors -join '; ')") }
if ($result.Risk -ne 'Low') { $problems.Add("Test-MtPack: risk is $($result.Risk), not Low.") }
if (@($result.Findings).Count -gt 0) { $problems.Add("Test-MtPack: $(@($result.Findings).Count) finding(s): $($result.Findings | Out-String)") }

$local = Join-Path $packPath 'tests/frameworks/ch-ikt-ms.json'
if ($FrameworkSource -match '^https?://') {
    $published = Join-Path ([System.IO.Path]::GetTempPath()) "ch-ikt-ms.$([guid]::NewGuid()).json"
    try {
        # Fails the script when the file cannot be downloaded, so a missing network never passes the check.
        Invoke-WebRequest -Uri $FrameworkSource -OutFile $published -UseBasicParsing
        $publishedBytes = [System.IO.File]::ReadAllBytes($published)
    } finally {
        Remove-Item -LiteralPath $published -ErrorAction SilentlyContinue
    }
} else {
    $publishedBytes = [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $FrameworkSource).Path)
}
$localBytes = [System.IO.File]::ReadAllBytes($local)
if ([System.Linq.Enumerable]::SequenceEqual($localBytes, $publishedBytes)) {
    Write-Host "Framework file matches $FrameworkSource."
} else {
    $problems.Add("Framework file ikt-ms/tests/frameworks/ch-ikt-ms.json differs from $FrameworkSource. Copy the published file.")
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Error $_ -ErrorAction Continue }
    exit 1
}
Write-Host 'The pack checks passed.'
