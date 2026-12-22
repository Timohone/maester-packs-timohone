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

    return Test-ThMfaAllUsers
}
