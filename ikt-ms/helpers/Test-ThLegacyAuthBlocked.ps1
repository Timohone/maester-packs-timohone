function Test-ThLegacyAuthBlocked {
    <#
    .SYNOPSIS
    Returns whether legacy authentication is blocked: security defaults are on, or an enabled Conditional Access
    policy blocks Exchange ActiveSync and other clients for all users and all cloud apps.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so legacy authentication is blocked for all users.'
        return $true
    }

    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            $types = @($_.conditions.clientAppTypes)
            @($_.conditions.users.includeUsers) -contains 'All' -and
            ($types -contains 'all' -or ($types -contains 'exchangeActiveSync' -and $types -contains 'other')) -and
            @($_.grantControls.builtInControls) -contains 'block' -and
            (Test-ThCaAppliesToAll -Policy $_ -IgnoreClientAppTypes)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy blocks the client apps ' +
            '"Exchange ActiveSync clients" and "Other clients" for all users and all cloud apps without further conditions. ' +
            'Report-only policies, and policies limited to certain apps, risk levels, platforms, locations, devices or ' +
            'authentication flows, do not count.')
        return $false
    }

    $result = Format-ThCaPolicyResult -Policy $policies -LicenceVerified $ca.LicenceVerified `
        -Intro 'Well done. These enabled Conditional Access policies block legacy authentication for all users:'
    Add-MtTestResultDetail -Result $result
    return $true
}
