function Test-ThIktGlobalAdminCount {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1004',
        Title              = 'Two to four permanent Global Administrators',
        Product            = 'entra',
        Feature            = 'roles',
        Area               = 'privileged-access',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1078.004', 'T1098'),
        Control            = 'ch-ikt-ms:PR.AC-4',
        Service            = 'Graph',
        Permission         = ('Graph:Scope:RoleManagement.Read.Directory | Graph:Scope:RoleManagement.Read.All',
            'Graph:Scope:GroupMember.Read.All | Graph:Scope:Directory.Read.All',
            'Graph:Scope:User.Read.All | Graph:Scope:Directory.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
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

    # Count only enabled accounts; the state is read in one batched request.
    $enabled = @{}
    if ($users.Count) {
        foreach ($state in @(Invoke-MtGraphRequest -RelativeUri 'users' -UniqueId @($users.id) -Select id, accountEnabled -ApiVersion v1.0)) {
            if ($state -and $state.accountEnabled -is [bool]) { $enabled["$($state.id)"] = $state.accountEnabled }
        }
        $unknown = @($users | Where-Object { -not $enabled.ContainsKey("$($_.id)") })
        if ($unknown.Count) {
            throw "Could not read whether $($unknown.Count) Global Administrator account(s) are enabled, so they cannot be counted."
        }
    }

    $counted = [System.Collections.Generic.List[object]]::new()
    $rows = foreach ($m in @($users) + @($others)) {
        $type = "$($m.'@odata.type')" -replace '^#microsoft\.graph\.', ''
        $name = "$(if ($m.userPrincipalName) { $m.userPrincipalName } elseif ($m.displayName) { $m.displayName } else { $m.id })" -replace '\|', '\|'
        $status = if ($m.'@odata.type' -ne $userType) { 'no: not a user, review it' }
        elseif ($permanentIds -and -not $permanentIds.Contains("$($m.id)")) { 'no: time-bound assignment' }
        elseif (-not $enabled["$($m.id)"]) { 'no: account disabled, remove the role' }
        else { $counted.Add($m); 'yes' }
        "| $name | $type | $status |"
    }
    $table = if ($rows) { "`n`n" + ((@('| Member | Type | Counted |', '| --- | --- | --- |') + $rows) -join "`n") } else { '' }

    $count = $counted.Count
    $inRange = $count -ge $MinimumCount -and $count -le $MaximumCount
    $summary = if ($inRange) {
        "$count enabled users permanently hold the Global Administrator role, which is between $MinimumCount and $MaximumCount."
    } elseif ($count -lt $MinimumCount) {
        "Only $count enabled user(s) permanently hold the Global Administrator role; at least $MinimumCount are needed so that " +
        'the tenant can still be administered when one account is unavailable.'
    } else {
        "$count enabled users permanently hold the Global Administrator role; at most $MaximumCount should. Assign less " +
        'privileged roles, or make the assignments eligible through Privileged Identity Management.'
    }
    $disabled = @($users | Where-Object { -not $enabled["$($_.id)"] })
    if ($disabled.Count) {
        $summary += " $($disabled.Count) disabled account(s) still hold the role and are not counted; remove the role from them."
    }

    if ($inRange -and $others.Count) {
        Add-MtTestResultDetail -Investigate -Result ("$summary`n`n$($others.Count) member(s) that are not users (such as service " +
            "principals) hold the role. Review each of them: an application with Global Administrator is standing privileged access.$table")
        return $null
    }
    Add-MtTestResultDetail -Result "$(if ($inRange) { 'Well done. ' })$summary$table"
    return $inRange
}
