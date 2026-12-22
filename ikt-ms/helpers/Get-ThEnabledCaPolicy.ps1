function Get-ThEnabledCaPolicy {
    <#
    .SYNOPSIS
    Returns the Conditional Access policies that are enforced (state 'enabled'; report-only policies are left out).

    .DESCRIPTION
    Returns nothing when the tenant cannot use Conditional Access: when listing the policies answers 403, or when
    the tenant's licences show no Entra ID P1 or better (policies left over from a trial are then not enforced).
    When the licences cannot be read, the policies decide.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    try {
        $policies = @(Get-MtConditionalAccessPolicy -ErrorAction Stop)
    } catch {
        $status = $_.Exception.Response.StatusCode
        if ("$status" -in 'Forbidden', '403') {
            Write-Verbose 'Conditional Access policies cannot be read (403); treating the tenant as having none.'
            return
        }
        throw
    }

    $enabled = @($policies | Where-Object state -EQ 'enabled')
    if ($enabled.Count -eq 0) { return }

    try {
        $licence = Get-MtLicenseInformation -Product EntraID -ErrorAction Stop
    } catch {
        Write-Verbose "The tenant's licences cannot be read ($($_.Exception.Message)); deciding from the Conditional Access policies."
        $licence = $null
    }
    if ($licence -eq 'Free') {
        Write-Verbose 'The tenant has no Entra ID P1, so its Conditional Access policies are not enforced.'
        return
    }
    $enabled
}
