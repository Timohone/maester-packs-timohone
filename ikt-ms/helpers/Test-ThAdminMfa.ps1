function Test-ThAdminMfa {
    <#
    .SYNOPSIS
    Returns whether Global Administrators must use multifactor authentication: security defaults are on, or an
    enabled Conditional Access policy requires MFA for the role (or all users without excluding it) and all cloud apps.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so administrators must use multifactor authentication at every sign-in.'
        return $true
    }

    $globalAdministrator = '62e90394-69f5-4237-9190-012177145e10'
    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            (Test-ThCaAppliesToAll -Policy $_ -RoleId $globalAdministrator) -and
            (Test-ThCaRequiresMfa -Policy $_)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy requires multifactor authentication ' +
            'for the Global Administrator role (or all users, without excluding that role) and all cloud apps without further ' +
            'conditions. Report-only policies, and policies limited to certain apps, risk levels, platforms, locations, ' +
            'devices, client apps or authentication flows, do not count.')
        return $false
    }

    $result = Format-ThCaPolicyResult -Policy $policies -LicenceVerified $ca.LicenceVerified `
        -Intro 'Well done. These enabled Conditional Access policies require multifactor authentication for Global Administrators:'
    Add-MtTestResultDetail -Result $result
    return $true
}
