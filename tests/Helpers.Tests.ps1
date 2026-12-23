#Requires -Modules Pester

BeforeAll {
    . (Join-Path $PSScriptRoot '../shared/helpers/Test-ThCaRequiresMfa.ps1')
    . (Join-Path $PSScriptRoot '../shared/helpers/Test-ThCaAppliesToAll.ps1')
    . (Join-Path $PSScriptRoot '../shared/helpers/Get-ThEnabledCaPolicy.ps1')
    . (Join-Path $PSScriptRoot '../shared/helpers/Test-ThGuestInvitesRestricted.ps1')
    . (Join-Path $PSScriptRoot '../shared/helpers/Test-ThSharePointAnonymousLinksOff.ps1')

    # An error as Graph throws it: an exception whose Response carries the status code.
    function New-GraphError([string] $Status, [string] $Body = '') {
        $exception = [System.Exception]::new("Response status code does not indicate success: $Status $Body")
        $exception | Add-Member -NotePropertyName Response -NotePropertyValue ([pscustomobject]@{ StatusCode = $Status })
        $exception
    }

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
        @{ Case = 'authentication flows set to none'; Change = @{ authenticationFlows = [pscustomobject]@{ transferMethods = 'none' } }; Expected = $true }
        @{ Case = 'an application filter in include mode'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('All'); excludeApplications = @(); applicationFilter = [pscustomobject]@{ mode = 'include'; rule = 'CustomSecurityAttribute.Sensitivity -eq "High"' } } }; Expected = $false }
        @{ Case = 'an application filter in exclude mode'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('All'); excludeApplications = @(); applicationFilter = [pscustomobject]@{ mode = 'exclude'; rule = 'CustomSecurityAttribute.Sensitivity -eq "Low"' } } }; Expected = $false }
        @{ Case = 'a time condition (beta)'; Change = @{ times = [pscustomobject]@{ includedRanges = @('2026-01-01T00:00:00Z/2026-02-01T00:00:00Z') } }; Expected = $false }
        @{ Case = 'device states (beta)'; Change = @{ deviceStates = [pscustomobject]@{ includeStates = @('All'); excludeStates = @('Compliant') } }; Expected = $false }
        @{ Case = 'all devices included'; Change = @{ devices = [pscustomobject]@{ includeDevices = @('All'); excludeDevices = @(); deviceFilter = $null } }; Expected = $true }
        @{ Case = 'excluded devices'; Change = @{ devices = [pscustomobject]@{ includeDevices = @('All'); excludeDevices = @('Compliant'); deviceFilter = $null } }; Expected = $false }
        @{ Case = 'some devices included'; Change = @{ devices = [pscustomobject]@{ includeDevices = @('Compliant'); excludeDevices = @(); deviceFilter = $null } }; Expected = $false }
        @{ Case = 'browser only'; Change = @{ clientAppTypes = @('browser') }; Expected = $false }
        @{ Case = 'one app'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('00000003-0000-0ff1-ce00-000000000000'); excludeApplications = @() } }; Expected = $false }
        @{ Case = 'an excluded app'; Change = @{ applications = [pscustomobject]@{ includeApplications = @('All'); excludeApplications = @('fa4efa4e-0000-4000-8000-0000000000f1') } }; Expected = $false }
    ) {
        Test-ThCaAppliesToAll -Policy (New-Policy $Change) | Should -Be $Expected
    }

    It 'is <Expected> for the Global Administrator role and <Case>' -ForEach @(
        @{ Case = 'the role included'; Users = @{ includeUsers = @(); includeRoles = @('62e90394-69f5-4237-9190-012177145e10'); excludeRoles = @() }; Expected = $true }
        @{ Case = 'all users included'; Users = @{ includeUsers = @('All'); includeRoles = @(); excludeRoles = @() }; Expected = $true }
        @{ Case = 'all users included and the role excluded'; Users = @{ includeUsers = @('All'); includeRoles = @(); excludeRoles = @('62e90394-69f5-4237-9190-012177145e10') }; Expected = $false }
        @{ Case = 'another role included'; Users = @{ includeUsers = @(); includeRoles = @('194ae4cb-b126-40b2-bd5b-6091b380977d'); excludeRoles = @() }; Expected = $false }
        @{ Case = 'a group included'; Users = @{ includeUsers = @(); includeGroups = @('fa4efa4e-0000-4000-8000-0000000002a1'); includeRoles = @(); excludeRoles = @() }; Expected = $false }
    ) {
        $policy = New-Policy @{ users = [pscustomobject]$Users }
        Test-ThCaAppliesToAll -Policy $policy -RoleId '62e90394-69f5-4237-9190-012177145e10' | Should -Be $Expected
    }

    It 'ignores the client app types when asked' {
        Test-ThCaAppliesToAll -Policy (New-Policy @{ clientAppTypes = @('exchangeActiveSync', 'other') }) -IgnoreClientAppTypes | Should -BeTrue
    }
}

Describe 'Get-ThEnabledCaPolicy' {
    BeforeAll {
        function Get-MtConditionalAccessPolicy { [pscustomobject]@{ id = 'fa4efa4e-0000-4000-8000-0000000000c1'; state = 'enabled' } }
    }

    It 'returns the policies, verified, with Entra ID P1' {
        function Get-MtLicenseInformation { 'P1' }
        $r = Get-ThEnabledCaPolicy
        @($r.Policies).Count | Should -Be 1
        $r.LicenceVerified | Should -BeTrue
    }

    It 'returns no policies with Entra ID Free' {
        function Get-MtLicenseInformation { 'Free' }
        @((Get-ThEnabledCaPolicy).Policies).Count | Should -Be 0
    }

    It 'returns the policies, unverified, when the licences answer 403' {
        function Get-MtLicenseInformation { throw (New-GraphError 'Forbidden') }
        $r = Get-ThEnabledCaPolicy
        @($r.Policies).Count | Should -Be 1
        $r.LicenceVerified | Should -BeFalse
    }

    It 'throws any other failure to read the licences' {
        function Get-MtLicenseInformation { throw (New-GraphError 'InternalServerError') }
        { Get-ThEnabledCaPolicy } | Should -Throw
    }
}

Describe 'Test-ThGuestInvitesRestricted' {
    BeforeAll {
        function Add-MtTestResultDetail([string] $Result, [switch] $Investigate) { $script:detail = @{ Result = $Result; Investigate = $Investigate.IsPresent } }
        function Invoke-MtGraphRequest([string] $RelativeUri, [string] $ApiVersion) {
            if ($RelativeUri -ne 'policies/authorizationPolicy') { throw "Unexpected request $RelativeUri" }
            $script:policy
        }
    }
    BeforeEach { $script:detail = $null }

    It 'is <Expected> for allowInvitesFrom <Value>' -ForEach @(
        @{ Value = 'none'; Expected = $true; Investigate = $false }
        @{ Value = 'adminsAndGuestInviters'; Expected = $true; Investigate = $false }
        @{ Value = 'adminsGuestInvitersAndAllMembers'; Expected = $null; Investigate = $true }
        @{ Value = 'everyone'; Expected = $false; Investigate = $false }
        @{ Value = 'unknownFutureValue'; Expected = $false; Investigate = $false }
    ) {
        $script:policy = [pscustomobject]@{ id = 'authorizationPolicy'; allowInvitesFrom = $Value }
        Test-ThGuestInvitesRestricted | Should -Be $Expected
        $script:detail.Investigate | Should -Be $Investigate
    }

    It 'throws for <Case>' -ForEach @(
        @{ Case = 'no allowInvitesFrom'; Policy = [pscustomobject]@{ id = 'authorizationPolicy' } }
        @{ Case = 'allowInvitesFrom null'; Policy = [pscustomobject]@{ id = 'authorizationPolicy'; allowInvitesFrom = $null } }
        @{ Case = 'no policy'; Policy = $null }
    ) {
        $script:policy = $Policy
        { Test-ThGuestInvitesRestricted } | Should -Throw -ExpectedMessage '*allowInvitesFrom*'
    }
}

Describe 'Test-ThSharePointAnonymousLinksOff' {
    BeforeAll {
        function Add-MtTestResultDetail([string] $Result, [string] $SkippedBecause, [string] $SkippedCustomReason) {
            $script:detail = @{ Result = $Result; SkippedBecause = $SkippedBecause; Reason = $SkippedCustomReason }
        }
        function Invoke-MtGraphRequest([string] $RelativeUri, [string] $ApiVersion) {
            if ($RelativeUri -ne 'admin/sharepoint/settings') { throw "Unexpected request $RelativeUri" }
            if ($script:failure) { throw $script:failure }
            $script:settings
        }
    }
    BeforeEach { $script:detail = $null; $script:failure = $null }

    It 'is <Expected> for sharingCapability <Value>' -ForEach @(
        @{ Value = 'disabled'; Expected = $true }
        @{ Value = 'existingExternalUserSharingOnly'; Expected = $true }
        @{ Value = 'externalUserSharingOnly'; Expected = $true }
        @{ Value = 'externalUserAndGuestSharing'; Expected = $false }
    ) {
        $script:settings = [pscustomobject]@{ sharingCapability = $Value }
        Test-ThSharePointAnonymousLinksOff | Should -BeExactly $Expected
        $script:detail.SkippedBecause | Should -BeNullOrEmpty
    }

    It 'throws for <Case>' -ForEach @(
        @{ Case = 'no sharingCapability'; Settings = [pscustomobject]@{ isLoopEnabled = $true } }
        @{ Case = 'sharingCapability null'; Settings = [pscustomobject]@{ sharingCapability = $null } }
        @{ Case = 'an unknown sharingCapability'; Settings = [pscustomobject]@{ sharingCapability = 'unknownFutureValue' } }
        @{ Case = 'no settings'; Settings = $null }
    ) {
        $script:settings = $Settings
        { Test-ThSharePointAnonymousLinksOff } | Should -Throw -ExpectedMessage '*sharingCapability*'
    }

    It 'skips with a reason when the settings answer <Status>' -ForEach @(
        @{ Status = 'Forbidden' }, @{ Status = '403' }, @{ Status = 'NotFound' }, @{ Status = '404' }
    ) {
        $script:failure = New-GraphError $Status
        Test-ThSharePointAnonymousLinksOff | Should -BeNullOrEmpty
        $script:detail.SkippedBecause | Should -Be 'Custom'
        $script:detail.Reason | Should -Not -BeNullOrEmpty
    }

    It 'skips with a reason when the tenant has no SharePoint licence (<Status>)' -ForEach @(@{ Status = 'BadRequest' }, @{ Status = '400' }) {
        $script:failure = New-GraphError $Status '{"error":{"code":"BadRequest","message":"Tenant does not have a SPO license."}}'
        Test-ThSharePointAnonymousLinksOff | Should -BeNullOrEmpty
        $script:detail.SkippedBecause | Should -Be 'Custom'
    }

    It 'throws any other failure (<Status>)' -ForEach @(@{ Status = 'InternalServerError' }, @{ Status = 'Unauthorized' }, @{ Status = 'BadRequest' }) {
        $script:failure = New-GraphError $Status
        { Test-ThSharePointAnonymousLinksOff } | Should -Throw
    }
}

Describe 'Test-ThGlobalAdminCount account type' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '../shared/helpers/Test-ThGlobalAdminCount.ps1')
        function Add-MtTestResultDetail([string] $Result, [switch] $Investigate) { $script:detail = @{ Result = $Result; Investigate = $Investigate.IsPresent } }
        function Get-MtLicenseInformation { 'P1' }
        function Get-MtRoleMember { $script:members }
        function Invoke-MtGraphRequest { $script:states }
        function New-Admin([int] $n, [string] $Upn) {
            $m = [ordered]@{ '@odata.type' = '#microsoft.graph.user'; id = ('fa4efa4e-0000-4000-8000-0000000001{0:d2}' -f $n) }
            if ($Upn) { $m.userPrincipalName = $Upn }
            [pscustomobject]$m
        }
    }
    BeforeEach { $script:detail = $null }

    It 'counts a member without userType whose user principal name has no #EXT#' {
        $script:members = @((New-Admin 1 'anna.admin@contoso.onmicrosoft.com'), (New-Admin 2 'beat.admin@contoso.onmicrosoft.com'))
        $script:states = @($script:members | ForEach-Object { [pscustomobject]@{ id = $_.id; accountEnabled = $true } })
        Test-ThGlobalAdminCount | Should -BeTrue
    }

    It 'throws when neither userType nor a user principal name can be read' {
        $script:members = @((New-Admin 1 'anna.admin@contoso.onmicrosoft.com'), (New-Admin 2 ''))
        $script:states = @(
            [pscustomobject]@{ id = $script:members[0].id; accountEnabled = $true; userType = 'Member'; userPrincipalName = 'anna.admin@contoso.onmicrosoft.com' }
            [pscustomobject]@{ id = $script:members[1].id; accountEnabled = $true })
        { Test-ThGlobalAdminCount } | Should -Throw -ExpectedMessage '*user type or user principal name*'
    }
}
