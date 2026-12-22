function Test-ThNdsgLegacyAuthBlocked {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1002',
        Title              = 'Legacy authentication is blocked',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1110.003', 'T1078'),
        Control            = ('ch-dsv:art-3.abs-1.lit-c', 'ch-dsg:art-8.abs-1'),
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThLegacyAuthBlocked
}
