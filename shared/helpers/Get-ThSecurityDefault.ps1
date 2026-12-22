function Get-ThSecurityDefault {
    <#
    .SYNOPSIS
    Returns the tenant's security defaults policy (identitySecurityDefaultsEnforcementPolicy); isEnabled says whether they are on.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    Invoke-MtGraphRequest -RelativeUri 'policies/identitySecurityDefaultsEnforcementPolicy' -ApiVersion v1.0
}
