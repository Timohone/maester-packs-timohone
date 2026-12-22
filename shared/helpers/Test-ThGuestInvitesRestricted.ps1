function Test-ThGuestInvitesRestricted {
    <#
    .SYNOPSIS
    Returns whether only administrators and users in the Guest Inviter role can invite guests; $null (Investigate)
    when all members can invite them as well.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $policy = Invoke-MtGraphRequest -RelativeUri 'policies/authorizationPolicy' -ApiVersion v1.0
    if ($null -eq $policy -or -not $policy.PSObject.Properties['allowInvitesFrom'] -or [string]::IsNullOrEmpty("$($policy.allowInvitesFrom)")) {
        throw 'The authorization policy has no allowInvitesFrom, so guest invitations cannot be checked.'
    }

    # Values of allowInvitesFrom on the authorizationPolicy resource (Microsoft Graph v1.0).
    switch ("$($policy.allowInvitesFrom)") {
        'none' {
            Add-MtTestResultDetail -Result 'Well done. Nobody can invite guests, not even administrators.'
            return $true
        }
        'adminsAndGuestInviters' {
            Add-MtTestResultDetail -Result 'Well done. Only administrators and users in the Guest Inviter role can invite guests.'
            return $true
        }
        'adminsGuestInvitersAndAllMembers' {
            Add-MtTestResultDetail -Investigate -Result ('All member users can invite guests, in addition to administrators and guest inviters. ' +
                'Check whether every member needs to, or limit invitations to administrators and the Guest Inviter role.')
            return $null
        }
        'everyone' {
            Add-MtTestResultDetail -Result ('Everyone in the organization, including guests and non-admins, can invite guests. ' +
                'Limit invitations to administrators and the Guest Inviter role in the external collaboration settings.')
            return $false
        }
        default {
            Add-MtTestResultDetail -Result ("Guest invitations use a setting this test does not know (allowInvitesFrom '$_'). " +
                'Limit invitations to administrators and the Guest Inviter role in the external collaboration settings.')
            return $false
        }
    }
}
