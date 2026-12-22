# IKT-Minimalstandard (Schweiz) – Microsoft Entra ID

A [Maester Pack](https://maester.dev/docs/packs) that checks Microsoft Entra ID against measures of the Swiss
[IKT-Minimalstandard](https://www.bacs.admin.ch/de/ikt-minimalstandard) (minimum standard for improving ICT
resilience, version 2023). Each test names the measure it supports in `Control` (`ch-ikt-ms:<measure>`), so the
Maester report lists the results under the standard's measures, next to the measures no test covers yet.

**Status: preview.** Not released yet. The first release follows a run against a real tenant.

The tests only read configuration; they change nothing in the tenant.

## Install and run

These commands work once a release exists.

    Install-MtPack Timohone/maester-packs-timohone/ikt-ms
    Connect-Maester
    Invoke-Maester -Pack TH.IKT

Maester's default Graph scopes cover what the pack reads; they include `RoleManagement.Read.All`, a superset of
`RoleManagement.Read.Directory`. The pack reads with `Policy.Read.All` (security defaults, Conditional Access,
authorization policy), `RoleManagement.Read.Directory` (Global Administrator assignments) and `Directory.Read.All`
(licences, members of role-assignable groups, account state of administrators). An account with the Global Reader
role is enough.

## Licences

Conditional Access needs Entra ID P1. In a tenant without it, the MFA tests pass when **security defaults** are on
and fail when they are off: security defaults are free, so a tenant without P1 is not exempt. Report-only
Conditional Access policies never count, because they enforce nothing. The tests of Global Administrators, user
consent and guest access work on Entra ID Free. This pack does not need Exchange Online or SharePoint.

## The framework file

`tests/frameworks/ch-ikt-ms.json` is a byte-identical copy of the catalogue published by
[swiss-controls](https://github.com/Timohone/swiss-controls) (`dist/maester/ch-ikt-ms.json`). It holds the measure
IDs and sections, not the standard's text. `tools/Test-Pack.ps1` fails when the copy differs from the published file.

## Tests

| ID | Title | Control | Severity |
| --- | --- | --- | --- |
| MP.TH.IKT.1001 | All users must use multifactor authentication | `ch-ikt-ms:PR.AC-7` | High |
| MP.TH.IKT.1002 | Administrators must use multifactor authentication | `ch-ikt-ms:PR.AC-7` | Critical |
| MP.TH.IKT.1003 | Legacy authentication is blocked | `ch-ikt-ms:PR.AC-3`, `ch-ikt-ms:PR.AC-7` | High |
| MP.TH.IKT.1004 | Two to four permanent Global Administrators | `ch-ikt-ms:PR.AC-4` | High |
| MP.TH.IKT.1005 | Users cannot consent to applications on their own | `ch-ikt-ms:PR.AC-1` | High |
| MP.TH.IKT.1006 | Guest users have restricted directory access | `ch-ikt-ms:PR.AC-4` | Medium |

MP.TH.IKT.1004 takes the parameters `MinimumCount` (default 2) and `MaximumCount` (default 4). Guest (B2B) holders
count toward the maximum but not the minimum, and make an otherwise passing result Investigate.

## Disclaimer

This is not legal advice and not a proof of compliance. A passing check covers only the technical setting it reads,
not whether a measure of the standard is met.

## License

The code is MIT licensed. The IKT-Minimalstandard is © Bundesamt für wirtschaftliche Landesversorgung BWL and
licensed under CC BY 4.0. The pack refers to its measures by ID and describes them in its own words. The full text is
in [swiss-controls](https://github.com/Timohone/swiss-controls).
