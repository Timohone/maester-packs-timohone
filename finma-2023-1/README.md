# FINMA-RS 2023/1 (Schweiz) – Microsoft 365

A [Maester Pack](https://maester.dev/docs/packs) that checks Microsoft 365 settings supporting a few technical
requirements of FINMA circular 2023/1 "Operational risks and resilience – banks"
([FINMA-RS 2023/1](https://www.finma.ch/de/~/media/finma/dokumente/dokumentencenter/myfinma/rundschreiben/finma-rs-2023-01-20221207.pdf)).
Each test names the margin numbers it supports in `Control` (`ch-finma-rs-2023-1:rz-<number>`), so the Maester
report lists the results under them.

**Status: preview.** Not released yet. The first release follows a run against a real tenant.

The tests only read configuration; they change nothing in the tenant.

## Who the circular is for, and what this pack covers

The circular addresses banks, and securities firms where it applies to them. Most of it is about governance:
managing operational risks, ICT and cyber risks, critical data, business continuity and operational resilience.
This pack covers only a few technical aspects of the sections on cyber risks (Rz 64 and 65) and critical data
(Rz 76 to 80) that a Microsoft 365 tenant setting can show:

- **Rz 64**: protect ICT and critical data against cyber attacks (MFA, legacy authentication).
- **Rz 65**: record and detect cyber attacks in good time (unified audit log).
- **Rz 76** and **Rz 77**: protect critical data against unauthorised access and monitor access (anonymous links,
  audit log).
- **Rz 78**: need-to-know, least privilege and a protected authorisation system (MFA, user consent, Global
  Administrators, anonymous links).
- **Rz 80**: higher security for people with elevated privileges and a list of them (administrator MFA, Global
  Administrators).

Which data is critical, and whether the measures are appropriate, is for the institution to decide.

## Install and run

These commands work once a release exists.

    Install-MtPack Timohone/maester-packs-timohone/finma-2023-1
    Connect-Maester -Service Graph, ExchangeOnline
    Invoke-Maester -Pack TH.FINMA

Maester's default Graph scopes cover what the pack reads: `Policy.Read.All` (security defaults, Conditional Access,
authorization policy), `RoleManagement.Read.Directory` (Global Administrator assignments; the defaults include
`RoleManagement.Read.All`), `Directory.Read.All` (licences, group members, account state of administrators) and
`SharePointTenantSettings.Read.All` (SharePoint and OneDrive sharing). An account with the Global Reader role is
enough. MP.TH.FINMA.1007 reads `Get-AdminAuditLogConfig` from Exchange Online; without an Exchange Online connection
Maester skips it.

## Licences and services

Conditional Access needs Entra ID P1. In a tenant without it, the MFA and legacy authentication tests pass when
**security defaults** are on and fail when they are off. MP.TH.FINMA.1006 is skipped, with the reason, when the
SharePoint settings cannot be read (no SharePoint Online in the tenant, or a missing permission).

## The framework file

`tests/frameworks/ch-finma-rs-2023-1.json` is a byte-identical copy of the catalogue published by
[swiss-controls](https://github.com/Timohone/swiss-controls) (`dist/maester/ch-finma-rs-2023-1.json`). It holds the
margin numbers and sections, not the text. `tools/Test-Pack.ps1` fails when the copy differs from the published file.

## Tests

| ID | Title | Control | Severity |
| --- | --- | --- | --- |
| MP.TH.FINMA.1001 | All users must use multifactor authentication | `ch-finma-rs-2023-1:rz-64`, `ch-finma-rs-2023-1:rz-78` | High |
| MP.TH.FINMA.1002 | Administrators must use multifactor authentication | `ch-finma-rs-2023-1:rz-80` | Critical |
| MP.TH.FINMA.1003 | Legacy authentication is blocked | `ch-finma-rs-2023-1:rz-64` | High |
| MP.TH.FINMA.1004 | Two to four permanent Global Administrators | `ch-finma-rs-2023-1:rz-78`, `ch-finma-rs-2023-1:rz-80` | High |
| MP.TH.FINMA.1005 | Users cannot consent to applications on their own | `ch-finma-rs-2023-1:rz-78` | High |
| MP.TH.FINMA.1006 | SharePoint and OneDrive do not allow anonymous links | `ch-finma-rs-2023-1:rz-76`, `ch-finma-rs-2023-1:rz-78` | High |
| MP.TH.FINMA.1007 | The unified audit log is turned on | `ch-finma-rs-2023-1:rz-65`, `ch-finma-rs-2023-1:rz-77` | High |

MP.TH.FINMA.1004 takes the parameters `MinimumCount` (default 2) and `MaximumCount` (default 4). Guest (B2B) holders
count toward the maximum but not the minimum, and make an otherwise passing result Investigate.

## Disclaimer

This is not legal advice and not a proof of compliance with FINMA-RS 2023/1. A passing check covers only the
technical setting it reads, not whether the institution manages its operational risks as the circular requires.

## License

The code is MIT licensed. FINMA circulars are, in our understanding, official works and not protected by
copyright (Art. 5 URG). The pack
refers to the margin numbers by number and describes them in its own words. The full text is in
[swiss-controls](https://github.com/Timohone/swiss-controls) and on [finma.ch](https://www.finma.ch).
