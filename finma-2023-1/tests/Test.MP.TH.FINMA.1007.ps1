function Test-ThFinmaUnifiedAuditLogOn {
    [MaesterTest(
        Id                 = 'MP.TH.FINMA.1007',
        Title              = 'The unified audit log is turned on',
        Product            = 'purview',
        Feature            = 'audit',
        Area               = 'logging-and-detection',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = 'T1685.002',
        Control            = ('ch-finma-rs-2023-1:rz-65', 'ch-finma-rs-2023-1:rz-77'),
        Service            = 'ExchangeOnline',
        Permission         = 'ExchangeOnline:Cmdlet:Get-AdminAuditLogConfig',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-ThUnifiedAuditLogOn
}
