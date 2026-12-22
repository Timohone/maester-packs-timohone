function Test-ThNdsgAnonymousLinksOff {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1005',
        Title              = 'SharePoint and OneDrive do not allow anonymous links',
        Product            = 'sharepoint',
        Feature            = 'external-sharing',
        Area               = 'external-access',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1213.002', 'T1530'),
        Control            = ('ch-dsv:art-3.abs-1.lit-a', 'ch-dsv:art-3.abs-3.lit-b', 'ch-dsg:art-8.abs-1'),
        Service            = 'Graph',
        Permission         = 'Graph:Scope:SharePointTenantSettings.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThSharePointAnonymousLinksOff
}
