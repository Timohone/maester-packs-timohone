function Test-ThNdsgUnifiedAuditLogOn {
    [MaesterTest(
        Id                 = 'MP.TH.NDSG.1006',
        Title              = 'The unified audit log is turned on',
        Product            = 'purview',
        Feature            = 'audit',
        Area               = 'logging-and-detection',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = 'T1685.002',
        Control            = ('ch-dsv:art-3.abs-3.lit-a', 'ch-dsv:art-3.abs-3.lit-c', 'ch-dsv:art-4.abs-1', 'ch-dsg:art-8.abs-1'),
        Service            = 'ExchangeOnline',
        Permission         = 'ExchangeOnline:Cmdlet:Get-AdminAuditLogConfig',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThUnifiedAuditLogOn
}
