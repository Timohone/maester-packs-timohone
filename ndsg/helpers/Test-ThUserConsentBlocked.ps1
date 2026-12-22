function Test-ThUserConsentBlocked {
    <#
    .SYNOPSIS
    Returns whether users cannot consent to applications on their own; $null (Investigate) when only the
    Microsoft low-impact consent policy is assigned.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $policy = Invoke-MtGraphRequest -RelativeUri 'policies/authorizationPolicy' -ApiVersion v1.0
    $permissions = $policy.defaultUserRolePermissions
    if ($null -eq $permissions -or -not $permissions.PSObject.Properties['permissionGrantPoliciesAssigned']) {
        throw 'The authorization policy has no defaultUserRolePermissions.permissionGrantPoliciesAssigned, so user consent cannot be checked.'
    }

    $self = @($permissions.permissionGrantPoliciesAssigned | Where-Object { "$_" -like 'ManagePermissionGrantsForSelf.*' })
    if ($self.Count -eq 0) {
        Add-MtTestResultDetail -Result 'Well done. No app consent policy is assigned to users, so they cannot consent to applications on their own.'
        return $true
    }

    $list = ($self | ForEach-Object { "- ``$_``" }) -join "`n"
    if ($self.Count -eq 1 -and $self[0] -eq 'ManagePermissionGrantsForSelf.microsoft-user-default-low') {
        Add-MtTestResultDetail -Investigate -Result ("Users can consent to apps from verified publishers and apps registered in this tenant, " +
            "for the permissions classified as low impact:`n`n$list`n`nCheck which permissions are classified as low impact, " +
            'or turn user consent off and use the admin consent workflow.')
        return $null
    }

    Add-MtTestResultDetail -Result ("Users can consent to applications on their own through these app consent policies:`n`n$list`n`n" +
        'Turn user consent off and use the admin consent workflow.')
    return $false
}
