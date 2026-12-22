# IKT-Minimalstandard (Schweiz) – Microsoft Entra ID

A [Maester Pack](https://maester.dev/docs/packs) that checks Microsoft Entra ID against measures of the Swiss
[IKT-Minimalstandard](https://www.bacs.admin.ch/de/ikt-minimalstandard) (minimum standard for improving ICT
resilience, version 2023). Each test names the measure it supports in `Control` (`ch-ikt-ms:<measure>`), so the
Maester report lists the results under the standard's measures, next to the measures no test covers yet.

The tests only read configuration; they change nothing in the tenant.

## Install and run

    Install-MtPack Timohone/maester-packs-timohone/ikt-ms
    Connect-Maester
    Invoke-Maester -Pack TH.IKT

Maester's default Graph scopes include what the pack reads (`Policy.Read.All`, and `Directory.Read.All` for the
tenant's licences). An account with the Global Reader role is enough.

## Licences

Conditional Access needs Entra ID P1. In a tenant without it, the MFA tests pass when **security defaults** are on
and fail when they are off: security defaults are free, so a tenant without P1 is not exempt. Report-only
Conditional Access policies never count, because they enforce nothing.

## The framework file

`tests/frameworks/ch-ikt-ms.json` is a byte-identical copy of the catalogue published by
[swiss-controls](https://github.com/Timohone/swiss-controls) (`dist/maester/ch-ikt-ms.json`). It holds the measure
IDs and sections, not the standard's text. `tools/Test-Pack.ps1` fails when the copy differs from the published file.

## Tests

| ID | Title | Measure | Severity |
| --- | --- | --- | --- |
| MP.TH.IKT.1001 | All users must use multifactor authentication | PR.AC-7 | High |
