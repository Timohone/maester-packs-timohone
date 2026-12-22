function Test-ThFinmaLegacyAuthBlocked {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1003',
        Title              = 'Legacy authentication is blocked',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1110.003', 'T1078'),
        Control            = 'ch-finma-rs-2023-1:rz-64',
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
