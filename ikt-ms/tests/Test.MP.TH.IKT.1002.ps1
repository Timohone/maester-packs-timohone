function Test-ThIktAdminMfa {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1002',
        Title              = 'Administrators must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'privileged-access',
        ResourceType       = 'Tenant',
        Severity           = 'Critical',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1078.004', 'T1110'),
        Control            = 'ch-ikt-ms:PR.AC-7',
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThAdminMfa
}
