function Test-ThNdsgGuestInvitesRestricted {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1004',
        Title              = 'Only administrators and guest inviters can invite guests',
        Product            = 'entra',
        Feature            = 'external-identities',
        Area               = 'external-access',
        ResourceType       = 'Tenant',
        Severity           = 'Medium',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1136.003', 'T1078.004'),
        Control            = ('ch-dsv:art-3.abs-1.lit-a', 'ch-dsg:art-8.abs-1'),
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThGuestInvitesRestricted
}
