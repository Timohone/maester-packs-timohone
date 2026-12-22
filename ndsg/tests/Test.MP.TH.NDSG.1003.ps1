function Test-ThNdsgUserConsentDisabled {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1003',
        Title              = 'Users cannot consent to applications on their own',
        Product            = 'entra',
        Feature            = 'app-consent',
        Area               = 'applications',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1528', 'T1566.002'),
        Control            = ('ch-dsv:art-3.abs-1.lit-a', 'ch-dsv:art-3.abs-3.lit-b', 'ch-dsg:art-8.abs-1'),
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThUserConsentBlocked
}
