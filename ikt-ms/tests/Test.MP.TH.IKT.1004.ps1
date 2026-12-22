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

    return Test-ThGlobalAdminCount -MinimumCount $MinimumCount -MaximumCount $MaximumCount
}
