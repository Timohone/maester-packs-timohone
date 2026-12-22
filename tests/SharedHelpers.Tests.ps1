#Requires -Modules Pester
# The helpers in every pack must be exact copies of shared/helpers (run ./tools/Sync-Helpers.ps1 after editing one).

Describe 'Shared helpers' {
    It 'every pack has an exact copy of shared/helpers' {
        $output = & pwsh -NoProfile -File (Join-Path $PSScriptRoot '../tools/Sync-Helpers.ps1') -Check 2>&1
        $LASTEXITCODE | Should -Be 0 -Because ($output -join "`n")
    }
}
