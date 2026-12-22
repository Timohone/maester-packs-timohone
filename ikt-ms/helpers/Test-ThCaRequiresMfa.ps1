function Test-ThCaRequiresMfa {
    <#
    .SYNOPSIS
    Returns whether a Conditional Access policy's grant controls can only be satisfied with multifactor authentication
    (the built-in control 'mfa' or an authentication strength).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Policy
    )

    $grant = $Policy.grantControls
    if ($null -eq $grant) { return $false }

    # Every control a user could satisfy; with OR, each one on its own grants access.
    $controls = @(@($grant.builtInControls) + @($grant.customAuthenticationFactors) + @($grant.termsOfUse) | Where-Object { $_ })
    if ($grant.authenticationStrength) { $controls += 'authenticationStrength' }
    if ($controls.Count -eq 0 -or $controls -contains 'block') { return $false }

    $mfa = @($controls | Where-Object { $_ -in 'mfa', 'authenticationStrength' })
    if ($grant.operator -eq 'AND' -or $controls.Count -eq 1) { return $mfa.Count -gt 0 }
    return $mfa.Count -eq $controls.Count
}
