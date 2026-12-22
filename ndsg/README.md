# nDSG / DSV (Schweiz) – Microsoft 365

A [Maester Pack](https://maester.dev/docs/packs) that checks Microsoft 365 settings supporting the data security
requirements of Swiss data protection law: the Federal Act on Data Protection
([DSG, SR 235.1](https://www.fedlex.admin.ch/eli/cc/2022/491/de), in force since 1 September 2023 as the "nDSG") and
the Data Protection Ordinance ([DSV, SR 235.11](https://www.fedlex.admin.ch/eli/cc/2022/568/de)). Each test names
the articles it supports in `Control` (`ch-dsv:<article>`, `ch-dsg:<article>`), so the Maester report lists the
results under them.

**Status: preview.** Not released yet. The first release follows a run against a real tenant.

The tests only read configuration; they change nothing in the tenant.

## What the law asks, and what this pack checks

DSG Art. 8 requires controllers and processors to secure personal data appropriately to the risk, with technical
and organisational measures. DSV Art. 3 names the goals of those measures: confidentiality (access control, user
control), availability and integrity, and traceability (input and disclosure control, detection of breaches).
DSV Art. 4 adds a logging duty, but only for some private processing: sensitive personal data processed on a large
scale, or high-risk profiling, where preventive measures are not enough. Whether it applies is up to you.

The law does not name settings. The tests check common Microsoft 365 settings that serve these goals; which measures
are appropriate for your processing is a decision the pack cannot make.

## Install and run

These commands work once a release exists.

    Install-MtPack Timohone/maester-packs-timohone/ndsg
    Connect-Maester -Service Graph, ExchangeOnline
    Invoke-Maester -Pack TH.NDSG

Maester's default Graph scopes cover what the pack reads: `Policy.Read.All` (security defaults, Conditional Access,
authorization policy), `Directory.Read.All` (licences) and `SharePointTenantSettings.Read.All` (SharePoint and
OneDrive sharing). An account with the Global Reader role is enough. MP.TH.NDSG.1006 reads
`Get-AdminAuditLogConfig` from Exchange Online; without an Exchange Online connection Maester skips it.

## Licences and services

Conditional Access needs Entra ID P1. In a tenant without it, the MFA and legacy authentication tests pass when
**security defaults** are on and fail when they are off. MP.TH.NDSG.1005 is skipped, with the reason, when the
SharePoint settings cannot be read (no SharePoint Online in the tenant, or a missing permission).

## The framework files

`tests/frameworks/ch-dsv.json` and `tests/frameworks/ch-dsg.json` are byte-identical copies of the catalogues
published by [swiss-controls](https://github.com/Timohone/swiss-controls) (`dist/maester/`). They hold the article
IDs and sections, not the text. `tools/Test-Pack.ps1` fails when a copy differs from the published file. The DSG
catalogue has more than 300 requirements, so the Maester report lists only the ones a test names.

## Tests

| ID | Title | Control | Severity |
| --- | --- | --- | --- |
| MP.TH.NDSG.1001 | All users must use multifactor authentication | `ch-dsv:art-3.abs-1.lit-c`, `ch-dsg:art-8.abs-1` | High |
| MP.TH.NDSG.1002 | Legacy authentication is blocked | `ch-dsv:art-3.abs-1.lit-c`, `ch-dsg:art-8.abs-1` | High |
| MP.TH.NDSG.1003 | Users cannot consent to applications on their own | `ch-dsv:art-3.abs-1.lit-a`, `ch-dsv:art-3.abs-3.lit-b`, `ch-dsg:art-8.abs-1` | High |
| MP.TH.NDSG.1004 | Only administrators and guest inviters can invite guests | `ch-dsv:art-3.abs-1.lit-a`, `ch-dsg:art-8.abs-1` | Medium |
| MP.TH.NDSG.1005 | SharePoint and OneDrive do not allow anonymous links | `ch-dsv:art-3.abs-1.lit-a`, `ch-dsv:art-3.abs-3.lit-b`, `ch-dsg:art-8.abs-1` | High |
| MP.TH.NDSG.1006 | The unified audit log is turned on | `ch-dsv:art-3.abs-3.lit-a`, `ch-dsv:art-3.abs-3.lit-c`, `ch-dsv:art-4.abs-1`, `ch-dsg:art-8.abs-1` | High |

## Disclaimer

This is not legal advice and not a proof of compliance with the DSG or the DSV. A passing check covers only the
technical setting it reads, not whether your data security is appropriate. The logging duty of DSV Art. 4 applies
only to certain processing; a passing audit log test does not show that it is met.

## License

The code is MIT licensed. The DSG and the DSV are official works of the Swiss Confederation and not protected by
copyright (Art. 5 URG). The pack refers to their articles by ID and describes them in its own words. The full text is
in [swiss-controls](https://github.com/Timohone/swiss-controls) and on [Fedlex](https://www.fedlex.admin.ch).
