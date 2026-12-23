<#
.SYNOPSIS
    Writes the hand-made Graph fixtures of every scenario of a pack under fixtures/<pack> and updates their index.json.

.DESCRIPTION
    The fixtures are fake data (IDs starting with fa4efa4e, domain contoso.onmicrosoft.com) in the shapes of the
    Microsoft Graph reference. Run it after changing a scenario here, then run Invoke-Pester ./tests. scenario.json
    (the expected results) is maintained by hand. Every Graph collection is written as a JSON array: wrap an array
    chosen in an if with ', @(...)', or PowerShell unrolls it.

    The builders (tenant, licences, policies, users, role assignments) are shared; each pack has its own section of
    scenarios below. To add a pack, add it to the ValidateSet of Pack and give it a section.

.PARAMETER Pack
    The pack folder whose scenarios are written.

.EXAMPLE
    ./tools/Build-Fixtures.ps1 -Pack ikt-ms

.EXAMPLE
    ./tools/Build-Fixtures.ps1 -Pack ndsg
#>
[CmdletBinding()]
param(
    [ValidateSet('ikt-ms', 'ndsg', 'finma-2023-1')]
    [string] $Pack = 'ikt-ms',

    [string] $Root = (Join-Path (Split-Path -Parent $PSScriptRoot) "fixtures/$Pack")
)
Import-Module Maester -MinimumVersion 3.1
$ErrorActionPreference = 'Stop'
$tenant = 'fa4efa4e-0000-4000-8000-000000000000'
$p1SkuId = '078d2b04-f1bd-4111-bbd5-b4b2f9bd5e50'

function Org([bool] $p1) {
    $plans = if ($p1) { , @(
        [ordered]@{ assignedDateTime = '2026-01-05T08:00:00Z'; capabilityStatus = 'Enabled'; service = 'AADPremiumService'; servicePlanId = '41781fb2-bc02-4b7c-bd55-b576c07bb09d' },
        [ordered]@{ assignedDateTime = '2026-01-05T08:00:00Z'; capabilityStatus = 'Enabled'; service = 'MultiFactorService'; servicePlanId = '8a256a2b-b617-496d-b51b-e76466e88db0' }) } else { , @() }
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#organization'
        value = @([ordered]@{
            id = $tenant; deletedDateTime = $null; businessPhones = @(); city = $null; country = $null; countryLetterCode = 'CH'
            createdDateTime = '2025-03-01T09:00:00Z'; displayName = 'Contoso'; marketingNotificationEmails = @()
            onPremisesLastSyncDateTime = $null; onPremisesSyncEnabled = $null; postalCode = $null; preferredLanguage = 'de'
            privacyProfile = $null; securityComplianceNotificationMails = @(); securityComplianceNotificationPhones = @()
            state = $null; street = $null; technicalNotificationMails = @('admin@contoso.onmicrosoft.com'); tenantType = 'AAD'
            assignedPlans = $plans; provisionedPlans = @()
            verifiedDomains = @([ordered]@{ capabilities = 'Email, OfficeCommunicationsOnline'; isDefault = $true; isInitial = $true; name = 'contoso.onmicrosoft.com'; type = 'Managed' })
        })
    }
}

function Skus([bool] $p1) {
    $value = if ($p1) { , @([ordered]@{
        accountName = 'contoso'; accountId = $tenant; appliesTo = 'User'; capabilityStatus = 'Enabled'; consumedUnits = 12
        id = "$($tenant)_$p1SkuId"
        prepaidUnits = [ordered]@{ enabled = 25; suspended = 0; warning = 0; lockedOut = 0 }
        servicePlans = @(
            [ordered]@{ servicePlanId = '41781fb2-bc02-4b7c-bd55-b576c07bb09d'; servicePlanName = 'AAD_PREMIUM'; provisioningStatus = 'Success'; appliesTo = 'User' },
            [ordered]@{ servicePlanId = '8a256a2b-b617-496d-b51b-e76466e88db0'; servicePlanName = 'MFA_PREMIUM'; provisioningStatus = 'Success'; appliesTo = 'User' })
        skuId = $p1SkuId; skuPartNumber = 'AAD_PREMIUM'; subscriptionIds = @('fa4efa4e-0000-4000-8000-0000000000a1')
    }) } else { , @() }
    [ordered]@{ '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#subscribedSkus'; value = $value }
}

# Entra ID P2 (AAD_PREMIUM_P2): the P1 SKU with the P2 service plan added.
function SkusP2 {
    $skus = Skus $true
    $sku = $skus.value[0]
    $sku.skuId = '84a661c4-e949-4bd2-a560-ed7766fcaf2b'; $sku.skuPartNumber = 'AAD_PREMIUM_P2'; $sku.id = "$($tenant)_$($sku.skuId)"
    $sku.servicePlans += [ordered]@{ servicePlanId = 'eec0eb4f-6444-4f95-aba0-50c24d67f998'; servicePlanName = 'AAD_PREMIUM_P2'; provisioningStatus = 'Success'; appliesTo = 'User' }
    $skus
}

function SecDefaults([bool] $on) {
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#policies/identitySecurityDefaultsEnforcementPolicy/$entity'
        id = '00000000-0000-0000-0000-000000000005'; displayName = 'Security Defaults'
        description = 'Security defaults is a set of basic identity security mechanisms recommended by Microsoft. When enabled, these recommendations will be automatically enforced in your organization. Administrators and users will be better protected from common identity related attacks.'
        isEnabled = $on
    }
}

function CaPolicy($id, $name, $state, $users, $apps, $clientAppTypes, $grant) {
    [ordered]@{
        id = $id; templateId = $null; displayName = $name; createdDateTime = '2026-01-10T10:00:00Z'; modifiedDateTime = '2026-02-01T10:00:00Z'
        state = $state; partialEnablementStrategy = $null; sessionControls = $null
        conditions = [ordered]@{
            userRiskLevels = @(); signInRiskLevels = @(); clientAppTypes = $clientAppTypes; servicePrincipalRiskLevels = @()
            insiderRiskLevels = $null; platforms = $null; locations = $null; devices = $null; clientApplications = $null; times = $null; deviceStates = $null
            applications = [ordered]@{ includeApplications = $apps; excludeApplications = @(); includeUserActions = @(); includeAuthenticationContextClassReferences = @(); applicationFilter = $null }
            users = $users
        }
        grantControls = $grant
    }
}
function Users($include, $exclude, $roles) {
    [ordered]@{ includeUsers = $include; excludeUsers = $exclude; includeGroups = @(); excludeGroups = @(); includeRoles = $roles; excludeRoles = @(); includeGuestsOrExternalUsers = $null; excludeGuestsOrExternalUsers = $null }
}
function Grant($controls) {
    [ordered]@{ operator = 'OR'; builtInControls = $controls; customAuthenticationFactors = @(); termsOfUse = @(); authenticationStrength = $null }
}

$breakGlass = 'fa4efa4e-0000-4000-8000-0000000000b1'
$globalAdmin = '62e90394-69f5-4237-9190-012177145e10'
$phishingResistant = [ordered]@{
    id = '00000000-0000-0000-0000-000000000004'; displayName = 'Phishing-resistant MFA'
    description = 'Phishing-resistant, Passwordless methods for the strongest protection, such as a FIDO2 security key'
    policyType = 'builtIn'; requirementsSatisfied = 'mfa'
    allowedCombinations = @('windowsHelloForBusiness', 'fido2', 'x509CertificateMultiFactor')
    createdDateTime = '2021-12-01T00:00:00Z'; modifiedDateTime = '2021-12-01T00:00:00Z'
}
$adminGrant = [ordered]@{ operator = 'OR'; builtInControls = @(); customAuthenticationFactors = @(); termsOfUse = @(); authenticationStrength = $phishingResistant }

function CaSet($state) {
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/beta/$metadata#identity/conditionalAccess/policies'
        value = @(
            CaPolicy 'fa4efa4e-0000-4000-8000-0000000000c1' 'CA001: Require MFA for all users' $state (Users @('All') @($breakGlass) @()) @('All') @('all') (Grant @('mfa'))
            CaPolicy 'fa4efa4e-0000-4000-8000-0000000000c2' 'CA002: Require phishing-resistant MFA for administrators' $state (Users @() @($breakGlass) @($globalAdmin)) @('All') @('all') $adminGrant
            CaPolicy 'fa4efa4e-0000-4000-8000-0000000000c3' 'CA003: Block legacy authentication' $state (Users @('All') @($breakGlass) @()) @('All') @('exchangeActiveSync', 'other') (Grant @('block'))
        )
    }
}

function AuthzPolicy([string[]] $selfConsent, [string] $guestRoleId, [string] $invitesFrom = 'everyone') {
    $grants = @(@($selfConsent | Where-Object { $_ } | ForEach-Object { "ManagePermissionGrantsForSelf.$_" }) +
        'ManagePermissionGrantsForOwnedResource.microsoft-dynamically-managed-permissions-for-team')
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#policies/authorizationPolicy/$entity'
        id = 'authorizationPolicy'; displayName = 'Authorization Policy'
        description = 'Used to manage authorization related settings across the company.'
        allowInvitesFrom = $invitesFrom; allowedToSignUpEmailBasedSubscriptions = $true; allowedToUseSSPR = $true
        allowEmailVerifiedUsersToJoinOrganization = $false; allowUserConsentForRiskyApps = $null; blockMsolPowerShell = $false
        guestUserRoleId = $guestRoleId
        defaultUserRolePermissions = [ordered]@{
            allowedToCreateApps = $false; allowedToCreateSecurityGroups = $true; allowedToCreateTenants = $false
            allowedToReadBitlockerKeysForOwnedDevice = $true; allowedToReadOtherUsers = $true
            permissionGrantPoliciesAssigned = $grants
        }
    }
}

function User([int] $n, [string] $name) {
    [ordered]@{
        '@odata.type' = '#microsoft.graph.user'; id = ('fa4efa4e-0000-4000-8000-0000000001{0:d2}' -f $n)
        businessPhones = @(); displayName = $name; givenName = $null; jobTitle = $null; mail = $null; mobilePhone = $null
        officeLocation = $null; preferredLanguage = $null; surname = $null
        userPrincipalName = "$(($name -replace '\s', '.').ToLower())@contoso.onmicrosoft.com"
    }
}
$adminGroup = [ordered]@{
    '@odata.type' = '#microsoft.graph.group'; id = 'fa4efa4e-0000-4000-8000-0000000002a1'; displayName = 'Global Administrators'
    description = 'Role-assignable group for the Global Administrator role'; groupTypes = @(); isAssignableToRole = $true
    mailEnabled = $false; mailNickname = 'global-administrators'; securityEnabled = $true
}
$automation = [ordered]@{
    '@odata.type' = '#microsoft.graph.servicePrincipal'; id = 'fa4efa4e-0000-4000-8000-0000000003a1'
    appId = 'fa4efa4e-0000-4000-8000-0000000003b1'; displayName = 'Contoso Automation'; accountEnabled = $true
    appDisplayName = 'Contoso Automation'; servicePrincipalType = 'Application'
}

# Active Global Administrator assignments (v1.0 roleAssignments with the principal expanded).
function RoleAssignments([object[]] $principals) {
    $i = 0
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#roleManagement/directory/roleAssignments(principal())'
        value = @(foreach ($p in $principals) {
                $i++
                [ordered]@{
                    id = ('fa4efa4e-0000-4000-8000-0000000004{0:d2}' -f $i); principalId = $p.id; directoryScopeId = '/'
                    roleDefinitionId = $globalAdmin; principal = $p
                }
            })
    }
}

# Active Global Administrator schedule instances (PIM, v1.0); an entry with an end date is time-bound.
function ScheduleInstances([object[]] $principals, [string[]] $timeBound) {
    $i = 0
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#roleManagement/directory/roleAssignmentScheduleInstances(principal())'
        value = @(foreach ($p in $principals) {
                $i++
                [ordered]@{
                    id = ('fa4efa4e-0000-4000-8000-0000000005{0:d2}' -f $i); principalId = $p.id; roleDefinitionId = $globalAdmin
                    directoryScopeId = '/'; appScopeId = $null; startDateTime = '2026-01-05T08:00:00Z'
                    endDateTime = $(if ($p.id -in $timeBound) { '2027-01-05T08:00:00Z' } else { $null })
                    assignmentType = 'Assigned'; memberType = 'Direct'
                    roleAssignmentOriginId = ('fa4efa4e-0000-4000-8000-0000000006{0:d2}' -f $i)
                    roleAssignmentScheduleId = ('fa4efa4e-0000-4000-8000-0000000007{0:d2}' -f $i); principal = $p
                }
            })
    }
}

$restrictedGuests = '2af84b1e-32c8-42b7-82bc-daa82404023b'
$limitedGuests = '10dae51f-b6af-4016-8d66-8c2a99b929b3'
$memberGuests = 'a0b1b346-4d3e-4e8b-98f8-753987be4970'
$pimUri = "v1.0/roleManagement/directory/roleAssignmentScheduleInstances?`$filter=roleDefinitionId eq '$globalAdmin' and assignmentType eq 'Assigned'&expand=principal"
$roleUri = "v1.0/roleManagement/directory/roleAssignments?`$filter=roleDefinitionId eq '$globalAdmin'&expand=principal"
$admin1 = User 1 'Anna Admin'; $admin2 = User 2 'Beat Admin'; $admin3 = User 3 'Carla Admin'; $admin4 = User 4 'Dario Admin'
$admin5 = User 5 'Elena Admin'; $breakGlassUser = User 99 'Emergency Access'
# A B2B guest from another tenant with the Global Administrator role.
$guestAdmin = User 50 'Gina Guest'
$guestAdmin.userPrincipalName = 'gina.guest_fabrikam.com#EXT#@contoso.onmicrosoft.com'
# An external account with userType Member (a converted B2B guest or a cross-tenant synced user).
$externalAdmin = User 51 'Xaver External'
$externalAdmin.userPrincipalName = 'xaver.external_fabrikam.com#EXT#@contoso.onmicrosoft.com'
$breakGlassUser.id = $breakGlass
$wellAdmins = @($admin1, $admin2, $breakGlassUser, $adminGroup)
$wellGroupMembers = @($admin3)
$wellTenant = @{ Admins = $wellAdmins; GroupMembers = $wellGroupMembers; Consent = @(); Guests = $restrictedGuests }

# Tenant-level SharePoint and OneDrive settings (v1.0 sharepointSettings, as GET admin/sharepoint/settings returns it).
function SpoSettings([string] $sharingCapability) {
    [ordered]@{
        '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#admin/sharepoint/settings/$entity'
        allowedDomainGuidsForSyncApp = @(); availableManagedPathsForSiteCreation = @('/sites/', '/teams/')
        deletedUserPersonalSiteRetentionPeriodInDays = 30; excludedFileExtensionsForSyncApp = @()
        idleSessionSignOut = [ordered]@{ isEnabled = $false; warnAfterInSeconds = 0; signOutAfterInSeconds = 0 }
        imageTaggingOption = 'basic'; isCommentingOnSitePagesEnabled = $true; isFileActivityNotificationEnabled = $true
        isLegacyAuthProtocolsEnabled = $false; isLoopEnabled = $true; isMacSyncAppEnabled = $true
        isRequireAcceptingUserToMatchInvitedUserEnabled = $true; isResharingByExternalUsersEnabled = $false
        isSharePointMobileNotificationEnabled = $true; isSharePointNewsfeedEnabled = $true; isSiteCreationEnabled = $true
        isSiteCreationUIEnabled = $true; isSitePagesCreationEnabled = $true; isSitesStorageLimitAutomatic = $true
        isSyncButtonHiddenOnPersonalSite = $false; isUnmanagedSyncAppForTenantRestricted = $false
        personalSiteDefaultStorageLimitInMB = 1048576; sharingAllowedDomainList = @(); sharingBlockedDomainList = @()
        sharingCapability = $sharingCapability; sharingDomainRestrictionMode = 'none'; siteCreationDefaultManagedPath = '/sites/'
        siteCreationDefaultStorageLimitInMB = 26214400; tenantDefaultTimezone = '(UTC+01:00) Amsterdam, Berlin, Bern, Rome, Stockholm, Vienna'
    }
}
function GraphError([string] $code, [string] $message, [int] $n) {
    [ordered]@{ error = [ordered]@{ code = $code; message = $message; innerError = [ordered]@{ date = '2026-12-22T10:00:00'; 'request-id' = ('fa4efa4e-0000-4000-8000-0000000008{0:d2}' -f $n); 'client-request-id' = ('fa4efa4e-0000-4000-8000-0000000009{0:d2}' -f $n) } } }
}

$common = @{ Path = $Root }
switch ($Pack) {
    { $_ -in 'ikt-ms', 'finma-2023-1' } {
        # finma-2023-1 has the checks of ikt-ms (without guest access) plus SharePoint sharing and the audit log.
        $scenarios = @{
            'well-configured'      = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled') } + $wellTenant
            'badly-configured'     = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabledForReportingButNotEnforced'); Admins = @($admin1, $automation); Consent = @('microsoft-user-default-legacy'); Guests = $memberGuests }
            'security-defaults'    = @{ P1 = $false; SD = $true; Admins = @($admin1, $breakGlassUser); Consent = @('microsoft-user-default-low'); Guests = $limitedGuests }
            'free-nothing'         = @{ P1 = $false; SD = $false; Ca403 = $true; Admins = @($admin1, $admin2, $admin3, $admin4, $admin5); Consent = @('fa4efa4e-custom-consent'); Guests = $limitedGuests }
            'risk-only-mfa'        = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled') } + $wellTenant
            'location-limited-mfa' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled') } + $wellTenant
            'licence-unreadable'   = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Sku403 = $true } + $wellTenant
            'admin-role-excluded'  = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled') } + $wellTenant
            'legacy-auth-not-blocked' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled') } + $wellTenant
            'disabled-admin'       = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $admin2); Disabled = @($admin2.id); Consent = @(); Guests = $restrictedGuests }
            'admin-state-unreadable' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $admin2); NoState = @($admin2.id); Consent = @(); Guests = $restrictedGuests }
            'pim-time-bound'       = @{ P1 = $true; P2 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $admin2); TimeBound = @($admin2.id); Consent = @(); Guests = $restrictedGuests }
            'service-principal-admin' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $admin2, $breakGlassUser, $automation); Consent = @(); Guests = $restrictedGuests }
            'guest-admin'          = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $guestAdmin); Consent = @(); Guests = $restrictedGuests }
            'external-member-admin' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $externalAdmin); MemberType = @($externalAdmin.id); Consent = @(); Guests = $restrictedGuests }
            'guest-admin-over-maximum' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($wellAdmins + $guestAdmin); GroupMembers = $wellGroupMembers; Consent = @(); Guests = $restrictedGuests }
            'guest-admin-extra'    = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Admins = @($admin1, $admin2, $guestAdmin); NoUserType = @($guestAdmin.id); Consent = @(); Guests = $restrictedGuests }
        }
        $risky = $scenarios['risk-only-mfa'].Ca.value[0]
        $risky.displayName = 'CA001: Require MFA for risky sign-ins'
        $risky.conditions.signInRiskLevels = @('high', 'medium')
        $located = $scenarios['location-limited-mfa'].Ca.value[0]
        $located.displayName = 'CA001: Require MFA outside trusted locations'
        $located.conditions.locations = [ordered]@{ includeLocations = @('All'); excludeLocations = @('AllTrusted') }
        $withoutAdmins = $scenarios['admin-role-excluded'].Ca.value[0]
        $withoutAdmins.displayName = 'CA001: Require MFA for all users except administrators'
        $withoutAdmins.conditions.users.excludeRoles = @($globalAdmin)
        $scenarios['admin-role-excluded'].Ca.value[1].state = 'disabled'
        $legacy = $scenarios['legacy-auth-not-blocked'].Ca.value[2]
        $legacy.displayName = 'CA003: Require MFA for legacy authentication'
        $legacy.grantControls = Grant @('mfa')
        if ($Pack -eq 'finma-2023-1') {
            foreach ($s in $scenarios.Values) { $s.Spo = 'externalUserSharingOnly' }
            $scenarios['badly-configured'].Spo = 'externalUserAndGuestSharing'
            $scenarios['free-nothing'].Spo = 'externalUserAndGuestSharing'
            $scenarios['security-defaults'].Spo = 'disabled'
            $scenarios['service-principal-admin'].Spo = 'existingExternalUserSharingOnly'
            $scenarios['no-sharepoint'] = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); SpoStatus = 400 } + $wellTenant
        }
    }
    'ndsg' {
        # No admin test in this pack, so no role assignments. free-nothing has the consent policies a new Free tenant has. Spo is the sharingCapability, SpoStatus an error answer.
        $well = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Consent = @(); Guests = $limitedGuests; Invites = 'adminsAndGuestInviters'; Spo = 'externalUserSharingOnly' }
        $scenarios = @{
            'well-configured'    = $well.Clone()
            'locked-down'        = @{ P1 = $false; SD = $true; Consent = @(); Guests = $restrictedGuests; Invites = 'none'; Spo = 'disabled' }
            'existing-guests-only' = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabled'); Consent = @(); Guests = $limitedGuests; Invites = 'adminsAndGuestInviters'; Spo = 'existingExternalUserSharingOnly' }
            'badly-configured'   = @{ P1 = $true; SD = $false; Ca = (CaSet 'enabledForReportingButNotEnforced'); Consent = @('microsoft-user-default-legacy'); Guests = $memberGuests; Invites = 'everyone'; Spo = 'externalUserAndGuestSharing' }
            'free-nothing'       = @{ P1 = $false; SD = $false; Ca403 = $true; Consent = @('microsoft-user-default-recommended', 'microsoft-user-default-allow-consent-apps'); Guests = $limitedGuests; Invites = 'everyone'; Spo = 'externalUserAndGuestSharing' }
            'members-can-invite' = $well.Clone()
            'no-sharepoint'      = $well.Clone()
            'sharepoint-unreadable' = $well.Clone()
        }
        $scenarios['members-can-invite'].Invites = 'adminsGuestInvitersAndAllMembers'
        $scenarios['no-sharepoint'].Spo = $null; $scenarios['no-sharepoint'].SpoStatus = 400
        $scenarios['sharepoint-unreadable'].Spo = $null; $scenarios['sharepoint-unreadable'].SpoStatus = 403
    }
}
foreach ($name in $scenarios.Keys) {
    $s = $scenarios[$name]
    $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/organization' -Response (Org $s.P1) -Note 'Tenant context of every run.'
    if ($s.Sku403) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/subscribedSkus' -StatusCode 403 `
            -Response ([ordered]@{ error = [ordered]@{ code = 'Authorization_RequestDenied'; message = 'Insufficient privileges to complete the operation.'; innerError = [ordered]@{ date = '2026-12-22T10:00:00'; 'request-id' = 'fa4efa4e-0000-4000-8000-0000000000e3'; 'client-request-id' = 'fa4efa4e-0000-4000-8000-0000000000e4' } } }) `
            -Note 'The licences cannot be read.'
    } else {
        $skus = if ($s.P2) { SkusP2 } else { Skus $s.P1 }
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/subscribedSkus' -Response $skus -Note $(if ($s.P2) { 'Entra ID P2 (AAD_PREMIUM_P2).' } elseif ($s.P1) { 'Entra ID P1 (AAD_PREMIUM).' } else { 'Entra ID Free: no subscriptions.' })
    }
    $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/policies/identitySecurityDefaultsEnforcementPolicy' -Response (SecDefaults $s.SD) -Note "Security defaults $(if ($s.SD) { 'on' } else { 'off' })."
    if ($s.Ca) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'beta/identity/conditionalAccess/policies' -Response $s.Ca -Note "Three Conditional Access policies, state $($s.Ca.value[0].state)."
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'beta/identity/conditionalAccess/plans' -Response ([ordered]@{ '@odata.context' = 'https://graph.microsoft.com/beta/$metadata#identity/conditionalAccess/plans'; value = @() }) -Note 'No Conditional Access policy plans.'
    }
    if ($s.Ca403) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'beta/identity/conditionalAccess/policies' -StatusCode 403 `
            -Response ([ordered]@{ error = [ordered]@{ code = 'AccessDenied'; message = 'Tenant does not have a SKU required for this operation.'; innerError = [ordered]@{ date = '2026-12-22T10:00:00'; 'request-id' = 'fa4efa4e-0000-4000-8000-0000000000e1'; 'client-request-id' = 'fa4efa4e-0000-4000-8000-0000000000e2' } } }) `
            -Note 'Without Entra ID P1, listing Conditional Access policies can answer 403.'
    }
    $invites = if ($s.Invites) { $s.Invites } else { 'everyone' }
    $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/policies/authorizationPolicy' -Response (AuthzPolicy $s.Consent $s.Guests $invites) `
        -Note "User consent: $(if ($s.Consent) { $s.Consent -join ', ' } else { 'off' }). Guest role $($s.Guests).$(if ($s.Invites) { " Invites from $invites." })"
    if ($s.Spo) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/admin/sharepoint/settings' -Response (SpoSettings $s.Spo) -Note "SharePoint sharing: $($s.Spo)."
    }
    if ($s.SpoStatus -eq 400) {
        # The answer a tenant without SharePoint Online gives, as recorded on a Free tenant.
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/admin/sharepoint/settings' -StatusCode 400 `
            -Response (GraphError 'BadRequest' 'Tenant does not have a SPO license.' 1) -Note 'A tenant without SharePoint Online.'
    }
    if ($s.SpoStatus -eq 403) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri 'v1.0/admin/sharepoint/settings' -StatusCode 403 `
            -Response (GraphError 'accessDenied' 'Access denied.' 2) -Note 'The SharePoint settings cannot be read.'
    }
    if ($null -eq $s.Admins) { continue }
    if ($s.P2) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri $pimUri -Response (ScheduleInstances $s.Admins $s.TimeBound) -Note 'Active Global Administrator assignments (PIM).'
    } else {
        $null = New-MtGraphFixture @common -Scenario $name -Uri $roleUri -Response (RoleAssignments $s.Admins) -Note 'Active Global Administrator assignments.'
    }
    foreach ($user in @(@($s.Admins) + @($s.GroupMembers) | Where-Object { $_ -and $_.'@odata.type' -eq '#microsoft.graph.user' })) {
        $on = $user.id -notin $s.Disabled
        $guest = $user.userPrincipalName -like '*#EXT#*'
        $body = [ordered]@{
            '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#users(id,accountEnabled,userType,userPrincipalName)/$entity'
            id = $user.id; accountEnabled = $on; userType = $(if ($guest -and $user.id -notin $s.MemberType) { 'Guest' } else { 'Member' }); userPrincipalName = $user.userPrincipalName
        }
        if ($user.id -in $s.NoState) { $body.Remove('accountEnabled') }
        if ($user.id -in $s.NoUserType) { $body.Remove('userType') }
        $note = if ($user.id -in $s.NoState) { 'The response has no accountEnabled field.' } else { "Account $(if ($on) { 'enabled' } else { 'disabled' })." }
        $note += $(if ($user.id -in $s.NoUserType) { ' No userType; the user principal name has #EXT#.' } else { " userType $($body.userType)." })
        $null = New-MtGraphFixture @common -Scenario $name -Uri "v1.0/users/$($user.id)?`$select=id,accountEnabled,userType,userPrincipalName" -Response $body -Note $note
    }
    foreach ($group in @($s.Admins | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.group' })) {
        $null = New-MtGraphFixture @common -Scenario $name -Uri "v1.0/groups/$($group.id)/members" `
            -Response ([ordered]@{ '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata#directoryObjects'; value = @($s.GroupMembers) }) `
            -Note "Members of the role-assignable group $($group.displayName)."
    }
}
Update-MtGraphFixtureIndex -Path $Root | Out-Null
