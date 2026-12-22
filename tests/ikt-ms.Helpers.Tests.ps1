#Requires -Modules Pester

BeforeAll {
    . (Join-Path $PSScriptRoot '../ikt-ms/helpers/Test-ThCaRequiresMfa.ps1')
    . (Join-Path $PSScriptRoot '../ikt-ms/helpers/Test-ThCaAppliesToAll.ps1')

    # Stand-in for Maester's command: a custom authentication strength resolved from Graph.
    function Invoke-MtGraphRequest([string] $RelativeUri, [string] $ApiVersion) {
        switch -Wildcard ($RelativeUri) {
            '*/fa4efa4e-0000-4000-8000-0000000000d1' { [pscustomobject]@{ requirementsSatisfied = 'mfa' } }
            '*/fa4efa4e-0000-4000-8000-0000000000d2' { [pscustomobject]@{ requirementsSatisfied = 'none' } }
            default { throw "Unexpected request $RelativeUri" }
        }
    }

    function New-Grant([string] $Operator = 'OR', [string[]] $Controls = @(), [object] $Strength = $null) {
        [pscustomobject]@{ grantControls = [pscustomobject]@{
                operator = $Operator; builtInControls = $Controls; customAuthenticationFactors = @(); termsOfUse = @(); authenticationStrength = $Strength
            }
        }
    }

    function New-Policy([hashtable] $Change = @{}) {
        $conditions = [ordered]@{
            userRiskLevels = @(); signInRiskLevels = @(); insiderRiskLevels = $null; clientAppTypes = @('all')
            platforms = $null; locations = $null; devices = $null; authenticationFlows = $null
            applications = [pscustomobject]@{ includeApplications = @('All'); excludeApplications = @() }
            users = [pscustomobject]@{ includeUsers = @('All'); excludeUsers = @('fa4efa4e-0000-4000-8000-0000000000b1') }
        }
        foreach ($key in $Change.Keys) { $conditions[$key] = $Change[$key] }
        [pscustomobject]@{ conditions = [pscustomobject]$conditions }
    }
}

Describe 'Test-ThCaRequiresMfa' {
    It 'is <Expected> for <Case>' -ForEach @(
        @{ Case = 'mfa alone'; Policy = { New-Grant -Controls 'mfa' }; Expected = $true }
        @{ Case = 'a strength with requirementsSatisfied mfa'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = 'fa4efa4e-0000-4000-8000-0000000000d9'; requirementsSatisfied = 'mfa' }) }; Expected = $true }
        @{ Case = 'a strength with requirementsSatisfied none'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = 'fa4efa4e-0000-4000-8000-0000000000d9'; requirementsSatisfied = 'none' }) }; Expected = $false }
        @{ Case = 'a built-in strength without requirementsSatisfied'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = '00000000-0000-0000-0000-000000000004' }) }; Expected = $true }
        @{ Case = 'a custom strength without requirementsSatisfied that Graph says is mfa'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = 'fa4efa4e-0000-4000-8000-0000000000d1' }) }; Expected = $true }
        @{ Case = 'a custom strength without requirementsSatisfied that Graph says is none'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = 'fa4efa4e-0000-4000-8000-0000000000d2' }) }; Expected = $false }
        @{ Case = 'mfa OR a strength that satisfies none'; Policy = { New-Grant -Controls 'mfa' -Strength ([pscustomobject]@{ requirementsSatisfied = 'none' }) }; Expected = $false }
        @{ Case = 'mfa AND compliant device'; Policy = { New-Grant -Operator AND -Controls 'mfa', 'compliantDevice' }; Expected = $true }
        @{ Case = 'mfa OR compliant device'; Policy = { New-Grant -Controls 'mfa', 'compliantDevice' }; Expected = $false }
        @{ Case = 'compliant device alone'; Policy = { New-Grant -Controls 'compliantDevice' }; Expected = $false }
        @{ Case = 'block'; Policy = { New-Grant -Controls 'block' }; Expected = $false }
        @{ Case = 'no grant controls'; Policy = { [pscustomobject]@{ grantControls = $null } }; Expected = $false }
    ) {
        Test-ThCaRequiresMfa -Policy (& $Policy) | Should -Be $Expected
    }
}

Describe 'Test-ThCaAppliesToAll' {
    It 'is <Expected> for <Case>' -ForEach @(
        @{ Case = 'an unconditional policy with an excluded user'; Change = @{}; Expected = $true }
        @{ Case = 'browser and mobile apps and desktop clients'; Change = @{ clientAppTypes = @('browser', 'mobileAppsAndDesktopClients') }; Expected = $true }
        @{ Case = 'all platforms'; Change = @{ platforms = [pscustomobject]@{ includePlatforms = @('all'); excludePlatforms = @() } }; Expected = $true }
        @{ Case = 'all locations'; Change = @{ locations = [pscustomobject]@{ includeLocations = @('All'); excludeLocations = @() } }; Expected = $true }
        @{ Case = 'sign-in risk'; Change = @{ signInRiskLevels = @('high') }; Expected = $false }
        @{ Case = 'user risk'; Change = @{ userRiskLevels = @('high') }; Expected = $false }
        @{ Case = 'insider risk'; Change = @{ insiderRiskLevels = 'elevated' }; Expected = $false }
        @{ Case = 'some platforms'; Change = @{ platforms = [pscustomobject]@{ includePlatforms = @('android'); excludePlatforms = @() } }; Expected = $false }
        @{ Case = 'an excluded platform'; Change = @{ platforms = [pscustomobject]@{ includePlatforms = @('all'); excludePlatforms = @('iOS') } }; Expected = $false }
        @{ Case = 'trusted locations excluded'; Change = @{ locations = [pscustomobject]@{ includeLocations = @('All'); excludeLocations = @('AllTrusted') } }; Expected = $false }
        @{ Case = 'a device filter'; Change = @{ devices = [pscustomobject]@{ deviceFilter = [pscustomobject]@{ mode = 'exclude'; rule = 'device.isCompliant -eq True' } } }; Expected = $false }
        @{ Case = 'an authentication flow'; Change = @{ authenticationFlows = [pscustomobject]@{ transferMethods = 'deviceCodeFlow' } }; Expected = $false }
        @{ Case = 'browser only'; Change = @{ clientAppTypes = @('browser') }; Expected = $false }
        @{ Case = 'one app'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('00000003-0000-0ff1-ce00-000000000000'); excludeApplications = @() } }; Expected = $false }
        @{ Case = 'an excluded app'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('All'); excludeApplications = @('fa4efa4e-0000-4000-8000-0000000000f1') } }; Expected = $false }
    ) {
        Test-ThCaAppliesToAll -Policy (New-Policy $Change) | Should -Be $Expected
    }

    It 'ignores the client app types when asked' {
        Test-ThCaAppliesToAll -Policy (New-Policy @{ clientAppTypes = @('exchangeActiveSync', 'other') }) -IgnoreClientAppTypes | Should -BeTrue
    }
}
