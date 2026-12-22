function Test-ThFinmaGlobalAdminCount {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1004',
        Title              = 'Two to four permanent Global Administrators',
        Product            = 'entra',
        Feature            = 'roles',
        Area               = 'privileged-access',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1078.004', 'T1098'),
        Control            = ('ch-finma-rs-2023-1:rz-78', 'ch-finma-rs-2023-1:rz-80'),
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
