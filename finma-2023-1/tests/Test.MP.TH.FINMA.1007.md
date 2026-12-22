The Microsoft 365 **unified audit log** is on, so user and admin activity in Exchange, SharePoint, OneDrive, Teams, Entra ID and other workloads is recorded and can be searched in Microsoft Purview.

FINMA circular 2023/1 **Rz 65** asks institutions to record and detect cyber attacks in good time, based on systematic and continuous monitoring of their ICT and critical data, and **Rz 77** that access to critical data is regulated systematically and monitored continuously. The unified audit log is the record of activity in Microsoft 365 that such monitoring needs. It does not monitor anything by itself: someone, or a SIEM, has to review it.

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
- [FINMA-RS 2023/1 Operational risks and resilience – banks (FINMA)](https://www.finma.ch/de/~/media/finma/dokumente/dokumentencenter/myfinma/rundschreiben/finma-rs-2023-01-20221207.pdf)

<!--- Results --->
%TestResult%
