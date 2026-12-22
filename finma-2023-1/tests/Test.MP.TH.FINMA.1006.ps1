function Test-ThFinmaAnonymousLinksOff {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1006',
        Title              = 'SharePoint and OneDrive do not allow anonymous links',
        Product            = 'sharepoint',
        Feature            = 'external-sharing',
        Area               = 'external-access',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1213.002', 'T1530'),
        Control            = ('ch-finma-rs-2023-1:rz-76', 'ch-finma-rs-2023-1:rz-78'),
        Service            = 'Graph',
        Permission         = 'Graph:Scope:SharePointTenantSettings.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThSharePointAnonymousLinksOff
}
