function Test-ThSharePointAnonymousLinksOff {
    <#
    .SYNOPSIS
    Returns whether the tenant-level sharing setting of SharePoint and OneDrive does not allow links that work without
    sign-in (Anyone links). Skips the test when the settings cannot be read (no SharePoint, or no permission).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $settings = Invoke-MtGraphRequest -RelativeUri 'admin/sharepoint/settings' -ApiVersion v1.0
    } catch {
        $status = $_.Exception.Response.StatusCode
        # A tenant without SharePoint Online answers 400 BadRequest "Tenant does not have a SPO license."
        $noSpo = "$status" -in 'BadRequest', '400' -and "$_ $($_.ErrorDetails.Message)" -match 'does not have a SPO license'
        if ($noSpo -or "$status" -in 'Forbidden', '403', 'NotFound', '404') {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason ("The SharePoint settings cannot be read ($status): the tenant has no " +
                'SharePoint Online, or the identity lacks SharePointTenantSettings.Read.All (Global Reader or SharePoint Administrator when signed in as a user).')
            return $null
        }
        throw
    }

    # Values of sharingCapability on the sharepointSettings resource (Microsoft Graph v1.0). The tenant level is the
    # ceiling: OneDrive and every site can only be as permissive as this, or less.
    $safe = @{
        'disabled'                        = 'External sharing is off: people can share only inside the organization.'
        'existingExternalUserSharingOnly' = 'People can share only with guests who are already in the directory.'
        'externalUserSharingOnly'         = 'People can share with new and existing guests, who must sign in or enter a verification code.'
    }
    $capability = if ($null -ne $settings -and $settings.PSObject.Properties['sharingCapability']) { "$($settings.sharingCapability)" } else { '' }

    if ($safe.ContainsKey($capability)) {
        Add-MtTestResultDetail -Result "Well done. Anyone links are not allowed in SharePoint and OneDrive. $($safe[$capability])"
        return $true
    }
    if ($capability -eq 'externalUserAndGuestSharing') {
        Add-MtTestResultDetail -Result ('SharePoint and OneDrive allow **Anyone** links: files and folders can be shared with links that work without sign-in. ' +
            'Lower external sharing to **New and existing guests** or less in the SharePoint admin center.')
        return $false
    }
    if ($capability -eq '') { throw 'The SharePoint settings have no sharingCapability, so external sharing cannot be checked.' }
    throw "The SharePoint settings have a sharingCapability this test does not know ('$capability'), so external sharing cannot be checked."
}
