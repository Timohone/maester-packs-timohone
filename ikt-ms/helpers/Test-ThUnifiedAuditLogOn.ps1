function Test-ThUnifiedAuditLogOn {
    <#
    .SYNOPSIS
    Returns whether the Microsoft 365 unified audit log is on (UnifiedAuditLogIngestionEnabled of the Exchange Online
    AdminAuditLogConfig). The test that calls it declares Service ExchangeOnline, so Maester skips it when Exchange
    Online is not connected.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $configs = @(Get-MtExo -Request AdminAuditLogConfig | Where-Object { $null -ne $_ })
    if ($configs.Count -eq 0) { throw 'Get-MtExo -Request AdminAuditLogConfig returned no configuration, so the unified audit log cannot be checked.' }

    $states = foreach ($config in $configs) {
        $value = if ($config.PSObject.Properties['UnifiedAuditLogIngestionEnabled']) { $config.UnifiedAuditLogIngestionEnabled }
        # Deserialized Exchange objects can carry the Boolean as text.
        if ($value -is [bool]) { $value }
        elseif ("$value" -in 'True', 'False') { "$value" -eq 'True' }
        else { throw "The AdminAuditLogConfig has no Boolean UnifiedAuditLogIngestionEnabled ('$value'), so the unified audit log cannot be checked." }
    }

    if (@($states) -notcontains $false) {
        Add-MtTestResultDetail -Result 'Well done. The unified audit log is on, so user and admin activity across Microsoft 365 is recorded and can be searched in Microsoft Purview.'
        return $true
    }
    Add-MtTestResultDetail -Result ('The unified audit log is **off**: user and admin activity in Microsoft 365 is not recorded. ' +
        'Turn on auditing in the Microsoft Purview portal (Audit) or with Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true.')
    return $false
}
