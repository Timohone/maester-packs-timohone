function Test-ThFinmaAdminMfa {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1002',
        Title              = 'Administrators must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'privileged-access',
        ResourceType       = 'Tenant',
        Severity           = 'Critical',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1078.004', 'T1110'),
        Control            = 'ch-finma-rs-2023-1:rz-80',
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
