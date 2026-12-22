function Test-ThCaAppliesToAll {
    <#
    .SYNOPSIS
    Returns whether a Conditional Access policy applies to every sign-in of the users it targets: all cloud apps, and
    no risk, platform, location, device filter or authentication flow condition that narrows it.

    .DESCRIPTION
    Which users the policy targets is left to the caller. Excluded users, groups, roles and guests do not stop a
    policy from applying to all; the caller lists them.

    .PARAMETER IgnoreClientAppTypes
    Do not require the policy to cover all client apps, for a policy aimed at certain clients (legacy authentication).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Policy,

        [switch] $IgnoreClientAppTypes
    )

    $c = $Policy.conditions
    if ($null -eq $c) { return $false }

    $apps = $c.applications
    if (@($apps.includeApplications) -notcontains 'All' -or @($apps.excludeApplications | Where-Object { $_ }).Count -gt 0) { return $false }

    foreach ($risk in 'signInRiskLevels', 'userRiskLevels', 'insiderRiskLevels') {
        if (@($c.$risk | Where-Object { $_ }).Count -gt 0) { return $false }
    }

    if ($null -ne $c.platforms) {
        if (@($c.platforms.includePlatforms) -notcontains 'all' -or @($c.platforms.excludePlatforms | Where-Object { $_ }).Count -gt 0) { return $false }
    }
    if ($null -ne $c.locations) {
        if (@($c.locations.includeLocations) -notcontains 'All' -or @($c.locations.excludeLocations | Where-Object { $_ }).Count -gt 0) { return $false }
    }
    if ($null -ne $c.devices -and $null -ne $c.devices.deviceFilter) { return $false }
    if ($null -ne $c.authenticationFlows) { return $false }

    if (-not $IgnoreClientAppTypes) {
        $types = @($c.clientAppTypes)
        if ($types -notcontains 'all' -and -not ($types -contains 'browser' -and $types -contains 'mobileAppsAndDesktopClients')) { return $false }
    }
    return $true
}
