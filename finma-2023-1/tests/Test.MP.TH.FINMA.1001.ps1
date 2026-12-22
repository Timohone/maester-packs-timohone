function Test-ThFinmaAllUsersMfa {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1001',
        Title              = 'All users must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1078', 'T1110'),
        Control            = ('ch-finma-rs-2023-1:rz-64', 'ch-finma-rs-2023-1:rz-78'),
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
