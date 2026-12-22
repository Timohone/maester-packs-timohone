The Microsoft 365 **unified audit log** is on, so user and admin activity in Exchange, SharePoint, OneDrive, Teams, Entra ID and other workloads is recorded and can be searched in Microsoft Purview.

**DSG Art. 8 para. 1** requires appropriate data security through technical and organisational measures. **DSV Art. 3 para. 3** asks for traceability: it must be possible to verify who entered or changed personal data and when (**let. a**, input control), and to detect security breaches quickly and limit their effects (**let. c**). **DSV Art. 4 para. 1** adds a duty to log storage, changes, disclosure, deletion and access, but only for some private controllers: those who process sensitive personal data on a large scale or carry out high-risk profiling, where preventive measures alone are not enough. Federal bodies have a broader duty under **DSV Art. 4 para. 2**: they log such operations for sensitive data and profiling, and decide on logging for all other automated processing after assessing the risk. Check whether your processing is in scope; the audit log is the source for such records in Microsoft 365, not a complete logging concept.

The test reads `UnifiedAuditLogIngestionEnabled` from the Exchange Online admin audit log configuration (`Get-AdminAuditLogConfig`):

- **Passed** when it is `True`.
- **Failed** when it is `False`.
- **Error** when the configuration or the property is missing.
- **Skipped** by Maester when Exchange Online is not connected (`Connect-Maester -Service ExchangeOnline`).

Retention is not checked: without an audit retention policy, Microsoft keeps audit records for 180 days.

#### Remediation action

1. In the [Microsoft Purview portal](https://purview.microsoft.com), go to **Solutions** > **Audit**.
2. If a banner says auditing is off, select **Start recording user and admin activity**. It can take up to 60 minutes to take effect.
3. Or, in Exchange Online PowerShell: `Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true`.

#### Related links

- [Turn auditing on or off](https://learn.microsoft.com/purview/audit-log-enable-disable)
- [Learn about auditing solutions in Microsoft Purview](https://learn.microsoft.com/purview/audit-solutions-overview)
- [DSG, SR 235.1 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/491/de)
- [DSV, SR 235.11 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/568/de)

<!--- Results --->
%TestResult%
