function Test-ThGlobalAdminCount {
    <#
    .SYNOPSIS
    Returns whether between MinimumCount and MaximumCount enabled users permanently hold the Global Administrator
    role; $null (Investigate) when the count is in range but guests or members that are not users hold the role.
    Guest and external accounts (userType Guest or #EXT# in the user principal name) count toward MaximumCount but not
    toward MinimumCount: they cannot stand in for the organisation's
    own administrators.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [ValidateRange(1, 1000)]
        [int] $MinimumCount = 2,

        [ValidateRange(1, 1000)]
        [int] $MaximumCount = 4
    )

    $globalAdministrator = '62e90394-69f5-4237-9190-012177145e10'
    $userType = '#microsoft.graph.user'
    $groupType = '#microsoft.graph.group'

    # Active members only: PIM-eligible assignments are not standing access. A role-assignable group is replaced by
    # its members, and a user who holds the role both directly and through a group is counted once.
    $members = @(Get-MtRoleMember -Role GlobalAdministrator -MemberStatus Active)
    $untyped = @($members | Where-Object { -not $_.'@odata.type' })
    if ($untyped.Count) {
        throw "Could not tell the object type of $($untyped.Count) Global Administrator role member(s), so they cannot be counted."
    }

    # With PIM (P2 or Governance), Get-MtRoleMember reads the active schedule instances but does not return their end
    # date. Read the same request (answered from the session cache) to tell permanent from time-bound assignments.
    # Without PIM, or when the PIM APIs reject the tenant as Maester's own fallback does, every assignment is permanent.
    $permanentIds = $null
    if ((Get-MtLicenseInformation -Product EntraID) -in 'P2', 'Governance') {
        try {
            $instances = @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleAssignmentScheduleInstances' -ApiVersion v1.0 `
                    -Filter "roleDefinitionId eq '$globalAdministrator' and assignmentType eq 'Assigned'" -QueryParameters @{ expand = 'principal' })
            $permanentIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
            foreach ($instance in $instances | Where-Object { $_ -and -not $_.endDateTime }) {
                $null = $permanentIds.Add("$($instance.principalId)")
                if ($instance.principal.'@odata.type' -eq $groupType) {
                    foreach ($m in @(Get-MtGroupMember -GroupId $instance.principalId)) { if ($m) { $null = $permanentIds.Add("$($m.id)") } }
                }
            }
        } catch {
            if ($_.ErrorDetails.Message -notmatch 'AadPremiumLicenseRequired') { throw }
            $permanentIds = $null
        }
    }

    $users = @($members | Where-Object '@odata.type' -EQ $userType)
    $others = @($members | Where-Object { $_.'@odata.type' -notin $userType, $groupType })

    # Count only enabled accounts, and tell external accounts from members; both are read in one batched request. An
    # account is external when userType is 'Guest' or its user principal name has '#EXT#' (B2B guests, and B2B or
    # cross-tenant synced accounts with userType Member). Without userType and user principal name it cannot be told.
    $enabled = @{}
    $guestIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    if ($users.Count) {
        foreach ($state in @(Invoke-MtGraphRequest -RelativeUri 'users' -UniqueId @($users.id) -Select id, accountEnabled, userType, userPrincipalName -ApiVersion v1.0)) {
            if (-not $state) { continue }
            if ($state.accountEnabled -is [bool]) { $enabled["$($state.id)"] = $state.accountEnabled }
            $upn = "$(if ($state.userPrincipalName) { $state.userPrincipalName } else { ($users | Where-Object id -EQ $state.id | Select-Object -First 1).userPrincipalName })"
            if (-not "$($state.userType)" -and -not $upn) {
                throw "Could not read the user type or user principal name of Global Administrator $($state.id), so it cannot be told whether the account is external."
            }
            if ("$($state.userType)" -eq 'Guest' -or $upn -like '*#EXT#*') { $null = $guestIds.Add("$($state.id)") }
        }
        $unknown = @($users | Where-Object { -not $enabled.ContainsKey("$($_.id)") })
        if ($unknown.Count) {
            throw "Could not read whether $($unknown.Count) Global Administrator account(s) are enabled, so they cannot be counted."
        }
    }

    $counted = [System.Collections.Generic.List[object]]::new()
    $countedGuests = [System.Collections.Generic.List[object]]::new()
    $rows = foreach ($m in @($users) + @($others)) {
        $type = "$($m.'@odata.type')" -replace '^#microsoft\.graph\.', ''
        if ($guestIds.Contains("$($m.id)")) { $type = 'external user' }
        $name = "$(if ($m.userPrincipalName) { $m.userPrincipalName } elseif ($m.displayName) { $m.displayName } else { $m.id })" -replace '\|', '\|'
        $status = if ($m.'@odata.type' -ne $userType) { 'no: not a user, review it' }
        elseif ($permanentIds -and -not $permanentIds.Contains("$($m.id)")) { 'no: time-bound assignment' }
        elseif (-not $enabled["$($m.id)"]) { 'no: account disabled, remove the role' }
        elseif ($guestIds.Contains("$($m.id)")) { $countedGuests.Add($m); 'toward the maximum only: external account, review it' }
        else { $counted.Add($m); 'yes' }
        "| $name | $type | $status |"
    }
    $table = if ($rows) { "`n`n" + ((@('| Member | Type | Counted |', '| --- | --- | --- |') + $rows) -join "`n") } else { '' }

    $count = $counted.Count
    $guestCount = $countedGuests.Count
    $total = $count + $guestCount
    $inRange = $count -ge $MinimumCount -and $total -le $MaximumCount
    $guestText = if ($guestCount) { " and $guestCount enabled external account(s) (guest or #EXT#)" } else { '' }
    $summary = if ($inRange) {
        if ($guestCount) {
            "$count enabled member users and $guestCount enabled external account(s) permanently hold the Global Administrator role. " +
            "That meets the minimum of $MinimumCount member users and stays within the maximum of $MaximumCount holders in all."
        } else {
            "$count enabled users permanently hold the Global Administrator role, which is between $MinimumCount and $MaximumCount."
        }
    } elseif ($count -lt $MinimumCount) {
        "Only $count enabled member user(s)$guestText permanently hold the Global Administrator role; at least $MinimumCount member users are " +
        'needed so that the tenant can still be administered when one account is unavailable. Guest and external accounts do not count toward the minimum.'
    } else {
        "$count enabled member user(s)$guestText permanently hold the Global Administrator role; at most $MaximumCount should. Assign less " +
        'privileged roles, or make the assignments eligible through Privileged Identity Management.'
    }
    $disabled = @($users | Where-Object { -not $enabled["$($_.id)"] })
    if ($disabled.Count) {
        $summary += " $($disabled.Count) disabled account(s) still hold the role and are not counted; remove the role from them."
    }

    if ($inRange -and ($others.Count -or $guestCount)) {
        $review = @()
        if ($guestCount) {
            $review += "$guestCount guest or external account(s) from another organisation hold the role. Review each of them: an external account with " +
            'Global Administrator is standing privileged access that your organisation does not manage.'
        }
        if ($others.Count) {
            $review += "$($others.Count) member(s) that are not users (such as service principals) hold the role. Review each of them: " +
            'an application with Global Administrator is standing privileged access.'
        }
        Add-MtTestResultDetail -Investigate -Result ("$summary`n`n$($review -join ' ')$table")
        return $null
    }
    Add-MtTestResultDetail -Result "$(if ($inRange) { 'Well done. ' })$summary$table"
    return $inRange
}
