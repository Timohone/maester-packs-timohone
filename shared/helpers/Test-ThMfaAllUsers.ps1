function Test-ThMfaAllUsers {
    <#
    .SYNOPSIS
    Returns whether all users must use multifactor authentication: security defaults are on, or an enabled
    Conditional Access policy requires MFA for all users and all cloud apps without further conditions.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so every user must register for and use multifactor authentication.'
        return $true
    }

    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            @($_.conditions.users.includeUsers) -contains 'All' -and
            (Test-ThCaAppliesToAll -Policy $_) -and
            (Test-ThCaRequiresMfa -Policy $_)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy requires multifactor authentication ' +
            'for all users and all cloud apps without further conditions. Report-only policies, and policies limited to ' +
            'certain apps, risk levels, platforms, locations, devices, client apps or authentication flows, do not count.')
        return $false
    }

    $result = Format-ThCaPolicyResult -Policy $policies -LicenceVerified $ca.LicenceVerified `
        -Intro 'Well done. These enabled Conditional Access policies require multifactor authentication for all users:'
    Add-MtTestResultDetail -Result $result
    return $true
}
