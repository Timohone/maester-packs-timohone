#Requires -Modules Pester
# Graph replay skips every test whose Service attribute names more than Graph, so the scenarios cannot show that such a
# test passes or fails. This file runs each of them, in every pack, with a mocked Get-MtExo: it must pass when the
# setting is on, fail when it is off, and end in an error when the data is missing. A new non-Graph test that this
# mock does not drive fails here until it gets its own cases.

BeforeDiscovery {
    Import-Module Maester -MinimumVersion 3.1 -ErrorAction Stop
    $root = Join-Path $PSScriptRoot '..'
    $tests = @(foreach ($manifest in Get-ChildItem -Path (Join-Path $root '*/maester-pack.json')) {
            foreach ($test in Get-MtTest -Path $manifest.Directory.FullName) {
                if (@($test.Service | Where-Object { $_ -ne 'Graph' }).Count -gt 0) {
                    @{ Id = $test.Id; Pack = $manifest.Directory.Name; PackPath = $manifest.Directory.FullName; File = $test.File; FunctionName = $test.FunctionName }
                }
            }
        })
}

BeforeAll {
    Import-Module Maester -MinimumVersion 3.1 -ErrorAction Stop
}

Describe '<Pack> <Id> with a mocked Exchange Online' -ForEach $tests {
    BeforeAll {
        foreach ($helper in Get-ChildItem -LiteralPath (Join-Path $PackPath 'helpers') -Filter *.ps1 -File -Recurse) { . $helper.FullName }
        . $File

        $script:exo = @{}
        function Get-MtExo([string] $Request) {
            if (-not $script:exo.ContainsKey($Request)) { throw "Unexpected request $Request" }
            $script:exo[$Request]
        }
        function Add-MtTestResultDetail {
            param([string] $Result, [switch] $Investigate, [string] $SkippedBecause, [string] $SkippedCustomReason, $SkippedError)
            $script:detail = @{ Result = $Result; Investigate = $Investigate.IsPresent; SkippedBecause = $SkippedBecause }
        }
    }

    BeforeEach { $script:detail = $null }

    It 'is <Expected> for <Case>' -ForEach @(
        @{ Case = 'UnifiedAuditLogIngestionEnabled $true'; Config = { [pscustomobject]@{ Identity = 'Admin Audit Log Settings'; UnifiedAuditLogIngestionEnabled = $true } }; Expected = $true }
        @{ Case = "UnifiedAuditLogIngestionEnabled 'True' (deserialized)"; Config = { [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = 'True' } }; Expected = $true }
        @{ Case = 'UnifiedAuditLogIngestionEnabled $false'; Config = { [pscustomobject]@{ Identity = 'Admin Audit Log Settings'; UnifiedAuditLogIngestionEnabled = $false } }; Expected = $false }
        @{ Case = "UnifiedAuditLogIngestionEnabled 'False' (deserialized)"; Config = { [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = 'False' } }; Expected = $false }
        @{ Case = 'two configurations, one of them off'; Config = { [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = $true }; [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = $false } }; Expected = $false }
    ) {
        $script:exo['AdminAuditLogConfig'] = @(& $Config)
        $result = & $FunctionName
        $result | Should -BeExactly $Expected
        $result | Should -BeOfType [bool]
        $script:detail.Result | Should -Not -BeNullOrEmpty
        $script:detail.SkippedBecause | Should -BeNullOrEmpty
    }

    It 'throws (Error) for <Case>' -ForEach @(
        @{ Case = 'a configuration without UnifiedAuditLogIngestionEnabled'; Config = { [pscustomobject]@{ Identity = 'Admin Audit Log Settings' } } }
        @{ Case = 'UnifiedAuditLogIngestionEnabled $null'; Config = { [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = $null } } }
        @{ Case = 'an unexpected value'; Config = { [pscustomobject]@{ UnifiedAuditLogIngestionEnabled = 'Enabled' } } }
        @{ Case = 'no configuration'; Config = { } }
        @{ Case = "Get-MtExo's error text"; Config = { 'Unable to obtain policy' } }
    ) {
        $script:exo['AdminAuditLogConfig'] = @(& $Config)
        { & $FunctionName } | Should -Throw -ExpectedMessage '*cannot be checked*'
    }
}
