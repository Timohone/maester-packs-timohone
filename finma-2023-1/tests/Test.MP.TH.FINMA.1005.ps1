function Test-ThFinmaUserConsentDisabled {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1005',
        Title              = 'Users cannot consent to applications on their own',
        Product            = 'entra',
        Feature            = 'app-consent',
        Area               = 'applications',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1528', 'T1566.002'),
        Control            = 'ch-finma-rs-2023-1:rz-78',
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThUserConsentBlocked
}
