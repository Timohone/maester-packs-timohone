function Test-ThIktAllUsersMfa {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1001',
        Title              = 'All users must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1078', 'T1110'),
        Control            = 'ch-ikt-ms:PR.AC-7',
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so every user must register for and use multifactor authentication.'
        return $true
    }

    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            @($_.conditions.users.includeUsers) -contains 'All' -and
            (Test-ThCaAppliesToAll -Policy $_) -and
            (Test-ThCaRequiresMfa -Policy $_)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy requires multifactor authentication ' +
            'for all users and all cloud apps without further conditions. Report-only policies, and policies limited to ' +
            'certain apps, risk levels, platforms, locations, devices, client apps or authentication flows, do not count.')
        return $false
    }

    $rows = foreach ($policy in $policies) {
        $users = $policy.conditions.users
        $excluded = @(@($users.excludeUsers) + @($users.excludeGroups) + @($users.excludeRoles) | Where-Object { $_ })
        if ($users.excludeGuestsOrExternalUsers) {
            $excluded += "guests or external users ($($users.excludeGuestsOrExternalUsers.guestOrExternalUserTypes))"
        }
        $name = "$($policy.displayName)" -replace '\|', '\|'
        $exclusions = if ($excluded.Count) { $excluded -join ', ' } else { 'none' }
        "| $name | $exclusions |"
    }
    $table = (@('| Policy | Excluded users, groups, roles and guests |', '| --- | --- |') + $rows) -join "`n"
    $result = "Well done. These enabled Conditional Access policies require multifactor authentication for all users:`n`n$table"
    if (-not $ca.LicenceVerified) {
        $result += ("`n`n**Note:** the tenant's licences could not be read, so it is not confirmed that the tenant has Entra ID P1 " +
            'and that these policies are enforced. Grant LicenseAssignment.Read.All (or Organization.Read.All) to confirm it.')
    }
    Add-MtTestResultDetail -Result $result
    return $true
}
