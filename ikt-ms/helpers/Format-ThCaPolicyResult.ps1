function Format-ThCaPolicyResult {
    <#
    .SYNOPSIS
    Returns the result text for Conditional Access policies that meet a test: the intro, a table of the policies with
    the users, groups, roles and guests they exclude, and a note when the tenant's licences could not be read.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Intro,

        [Parameter(Mandatory)]
        [object[]] $Policy,

        [bool] $LicenceVerified = $true
    )

    $rows = foreach ($p in $Policy) {
        $users = $p.conditions.users
        $excluded = @(@($users.excludeUsers) + @($users.excludeGroups) + @($users.excludeRoles) | Where-Object { $_ })
        if ($users.excludeGuestsOrExternalUsers) {
            $excluded += "guests or external users ($($users.excludeGuestsOrExternalUsers.guestOrExternalUserTypes))"
        }
        $name = "$($p.displayName)" -replace '\|', '\|'
        $exclusions = if ($excluded.Count) { $excluded -join ', ' } else { 'none' }
        "| $name | $exclusions |"
    }
    $table = (@('| Policy | Excluded users, groups, roles and guests |', '| --- | --- |') + $rows) -join "`n"
    $result = "$Intro`n`n$table"
    if (-not $LicenceVerified) {
        $result += ("`n`n**Note:** the tenant's licences could not be read, so it is not confirmed that the tenant has Entra ID P1 " +
            'and that these policies are enforced. Grant LicenseAssignment.Read.All (or Organization.Read.All) to confirm it.')
    }
    $result
}
