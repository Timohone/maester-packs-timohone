function Test-ThIktUserConsentDisabled {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1005',
        Title              = 'Users cannot consent to applications on their own',
        Product            = 'entra',
        Feature            = 'app-consent',
        Area               = 'applications',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Medium',
        ImplementationCost = 'Low',
        Mitre              = ('T1528', 'T1566.002'),
        Control            = 'ch-ikt-ms:PR.AC-1',
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThUserConsentBlocked
}
