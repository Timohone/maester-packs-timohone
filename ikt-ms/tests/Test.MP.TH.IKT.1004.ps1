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
        Permission         = ('Graph:Scope:RoleManagement.Read.Directory',
            'Graph:Scope:GroupMember.Read.All | Graph:Scope:Directory.Read.All',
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

    # Active members only: PIM-eligible assignments are not standing access. A role-assignable group is replaced by
    # its members, and a user who holds the role both directly and through a group is counted once.
    $members = @(Get-MtRoleMember -Role GlobalAdministrator -MemberStatus Active)
    $untyped = @($members | Where-Object { -not $_.'@odata.type' })
    if ($untyped.Count) {
        throw "Could not tell the object type of $($untyped.Count) Global Administrator role member(s), so they cannot be counted."
    }
    $users = @($members | Where-Object '@odata.type' -EQ '#microsoft.graph.user')
    $others = @($members | Where-Object { $_.'@odata.type' -notin '#microsoft.graph.user', '#microsoft.graph.group' })

    $rows = foreach ($m in @($users) + @($others)) {
        $type = "$($m.'@odata.type')" -replace '^#microsoft\.graph\.', ''
        $name = "$(if ($m.userPrincipalName) { $m.userPrincipalName } elseif ($m.displayName) { $m.displayName } else { $m.id })" -replace '\|', '\|'
        "| $name | $type |"
    }
    $table = if ($rows) { "`n`n" + ((@('| Member | Type |', '| --- | --- |') + $rows) -join "`n") } else { '' }
    $note = if ($others.Count) {
        "`n`n$($others.Count) member(s) that are not users (such as service principals) hold the role. They are not counted, " +
        'but each standing non-user assignment of Global Administrator should be reviewed.'
    } else { '' }

    $count = $users.Count
    $pass = $count -ge $MinimumCount -and $count -le $MaximumCount
    $summary = if ($pass) {
        "Well done. $count users permanently hold the Global Administrator role, which is between $MinimumCount and $MaximumCount."
    } elseif ($count -lt $MinimumCount) {
        "Only $count user(s) permanently hold the Global Administrator role; at least $MinimumCount are needed so that the " +
        'tenant can still be administered when one account is unavailable.'
    } else {
        "$count users permanently hold the Global Administrator role; at most $MaximumCount should. Assign less privileged " +
        'roles, or make the assignments eligible through Privileged Identity Management.'
    }
    Add-MtTestResultDetail -Result "$summary$table$note"
    return $pass
}
