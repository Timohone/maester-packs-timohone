function Test-ThNdsgAllUsersMfa {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1001',
        Title              = 'All users must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1078', 'T1110'),
        Control            = ('ch-dsv:art-3.abs-1.lit-c', 'ch-dsg:art-8.abs-1'),
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThMfaAllUsers
}
