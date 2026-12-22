function Get-ThEnabledCaPolicy {
    <#
    .SYNOPSIS
    Returns the Conditional Access policies that are enforced (state 'enabled'; report-only policies are left out).

    .DESCRIPTION
    Returns nothing when the tenant cannot use Conditional Access: when listing the policies answers 403, or when
    the tenant has no Entra ID P1 or better (policies left over from a trial are then not enforced).
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    try {
        $policies = @(Get-MtConditionalAccessPolicy -ErrorAction Stop)
    } catch {
        $status = $_.Exception.Response.StatusCode
        if ("$status" -in 'Forbidden', '403') {
            Write-Verbose "Conditional Access policies cannot be read (403); treating the tenant as having none."
            return
        }
        throw
    }

    $enabled = @($policies | Where-Object state -EQ 'enabled')
    if ($enabled.Count -eq 0) { return }
    if ((Get-MtLicenseInformation -Product EntraID) -eq 'Free') {
        Write-Verbose "The tenant has no Entra ID P1, so its Conditional Access policies are not enforced."
        return
    }
    $enabled
}
