function Test-ThIktLegacyAuthBlocked {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1003',
        Title              = 'Legacy authentication is blocked',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1110.003', 'T1078'),
        Control            = ('ch-ikt-ms:PR.AC-3', 'ch-ikt-ms:PR.AC-7'),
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
