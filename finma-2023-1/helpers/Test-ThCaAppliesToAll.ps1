function Test-ThCaAppliesToAll {
    <#
    .SYNOPSIS
    Returns whether a Conditional Access policy applies to every sign-in of the users it targets: all cloud apps, and
    no application filter, risk, platform, location, device, time or authentication flow condition that narrows it.

    .DESCRIPTION
    Which users the policy targets is left to the caller, unless RoleId is given. Excluded users, groups and guests
    do not stop a policy from applying to all; the caller lists them.

    .PARAMETER RoleId
    Also require the policy to target the holders of this directory role (template ID): it includes all users or
    the role, and does not exclude the role.

    .PARAMETER IgnoreClientAppTypes
    Do not require the policy to cover all client apps, for a policy aimed at certain clients (legacy authentication).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Policy,

        [switch] $IgnoreClientAppTypes,

        [string] $RoleId
    )

    $c = $Policy.conditions
    if ($null -eq $c) { return $false }

    if ($RoleId) {
        $users = $c.users
        if (@($users.excludeRoles) -contains $RoleId) { return $false }
        if (@($users.includeUsers) -notcontains 'All' -and @($users.includeRoles) -notcontains $RoleId) { return $false }
    }

    $apps = $c.applications
    if (@($apps.includeApplications) -notcontains 'All' -or @($apps.excludeApplications | Where-Object { $_ }).Count -gt 0) { return $false }
    if ($null -ne $apps.applicationFilter) { return $false }

    foreach ($risk in 'signInRiskLevels', 'userRiskLevels', 'insiderRiskLevels') {
        if (@($c.$risk | Where-Object { $_ }).Count -gt 0) { return $false }
    }

    if ($null -ne $c.platforms) {
        if (@($c.platforms.includePlatforms) -notcontains 'all' -or @($c.platforms.excludePlatforms | Where-Object { $_ }).Count -gt 0) { return $false }
    }
    if ($null -ne $c.locations) {
        if (@($c.locations.includeLocations) -notcontains 'All' -or @($c.locations.excludeLocations | Where-Object { $_ }).Count -gt 0) { return $false }
    }
    if ($null -ne $c.devices) {
        $includeDevices = @($c.devices.includeDevices | Where-Object { $_ })
        if ($null -ne $c.devices.deviceFilter -or @($c.devices.excludeDevices | Where-Object { $_ }).Count -gt 0) { return $false }
        if ($includeDevices.Count -gt 0 -and ($includeDevices.Count -gt 1 -or $includeDevices[0] -ne 'All')) { return $false }
    }
    if ($null -ne $c.deviceStates) { return $false }
    if ($null -ne $c.times) { return $false }
    $transfer = "$($c.authenticationFlows.transferMethods)"
    if ($transfer -and $transfer -ne 'none') { return $false }

    if (-not $IgnoreClientAppTypes) {
        $types = @($c.clientAppTypes)
        if ($types -notcontains 'all' -and -not ($types -contains 'browser' -and $types -contains 'mobileAppsAndDesktopClients')) { return $false }
    }
    return $true
}
