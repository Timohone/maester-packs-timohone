function Test-ThIktGuestAccessRestricted {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1006',
        Title              = 'Guest users have restricted directory access',
        Product            = 'entra',
        Feature            = 'external-identities',
        Area               = 'external-access',
        ResourceType       = 'Tenant',
        Severity           = 'Medium',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1087.004', 'T1069.003'),
        Control            = 'ch-ikt-ms:PR.AC-4',
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThGuestAccessRestricted
}
