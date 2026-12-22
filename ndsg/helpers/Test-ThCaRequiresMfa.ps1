function Test-ThCaRequiresMfa {
    <#
    .SYNOPSIS
    Returns whether a Conditional Access policy's grant controls can only be satisfied with multifactor authentication:
    the built-in control 'mfa', or an authentication strength whose requirementsSatisfied is 'mfa'.

    .DESCRIPTION
    With OR, every control in the list must be MFA, since any one of them grants access. With AND, one MFA control is
    enough. When the policy carries an authentication strength without requirementsSatisfied, the built-in strengths
    (multifactor, passwordless, phishing-resistant) count as MFA, and any other is read from Graph.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Policy
    )

    $grant = $Policy.grantControls
    if ($null -eq $grant) { return $false }

    $controls = @(@($grant.builtInControls) + @($grant.customAuthenticationFactors) + @($grant.termsOfUse) | Where-Object { $_ })
    $isMfa = @($controls | ForEach-Object { $_ -eq 'mfa' })

    $strength = $grant.authenticationStrength
    if ($strength) {
        $satisfied = $strength.requirementsSatisfied
        if (-not $satisfied) {
            $builtInMfa = '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000004'
            $satisfied = if ($strength.id -in $builtInMfa) { 'mfa' } elseif ($strength.id) {
                (Invoke-MtGraphRequest -RelativeUri "policies/authenticationStrengthPolicies/$($strength.id)" -ApiVersion v1.0).requirementsSatisfied
            }
        }
        $isMfa += $satisfied -eq 'mfa'
    }

    if ($isMfa.Count -eq 0 -or $controls -contains 'block') { return $false }
    if ($grant.operator -eq 'AND') { return $isMfa -contains $true }
    return $isMfa -notcontains $false
}
