function Get-ThEnabledCaPolicy {
    <#
    .SYNOPSIS
    Returns the Conditional Access policies that are enforced (state 'enabled'; report-only policies are left out).

    .DESCRIPTION
    Returns an object with Policies and LicenceVerified. Policies is empty when the tenant cannot use Conditional
    Access: when listing the policies answers 403, or when the tenant's licences show no Entra ID P1 or better
    (policies left over from a trial are then not enforced). When the licences cannot be read (401 or 403), the
    enabled policies are returned with LicenceVerified $false, so the caller can say that enforcement is unconfirmed.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    $none = [pscustomobject]@{ Policies = @(); LicenceVerified = $true }

    try {
        $policies = @(Get-MtConditionalAccessPolicy -ErrorAction Stop)
    } catch {
        $status = $_.Exception.Response.StatusCode
        if ("$status" -in 'Forbidden', '403') {
            Write-Verbose 'Conditional Access policies cannot be read (403); treating the tenant as having none.'
            return $none
        }
        throw
    }

    $enabled = @($policies | Where-Object state -EQ 'enabled')
    if ($enabled.Count -eq 0) { return $none }

    try {
        $licence = Get-MtLicenseInformation -Product EntraID -ErrorAction Stop
    } catch {
        $status = $_.Exception.Response.StatusCode
        if ("$status" -notin 'Forbidden', '403', 'Unauthorized', '401') { throw }
        Write-Verbose "The tenant's licences cannot be read ($status); deciding from the Conditional Access policies."
        return [pscustomobject]@{ Policies = $enabled; LicenceVerified = $false }
    }
    if ($licence -eq 'Free') {
        Write-Verbose 'The tenant has no Entra ID P1, so its Conditional Access policies are not enforced.'
        return $none
    }
    [pscustomobject]@{ Policies = $enabled; LicenceVerified = $true }
}
