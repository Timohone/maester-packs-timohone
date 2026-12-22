# Maester Packs by Timohone

[Maester Packs](https://maester.dev/docs/packs) that check Microsoft 365 configuration against Swiss regulations and
standards. Every pack needs Maester 3.1 or later.

**Status: preview.** Not released yet. The first release follows a run against a real tenant. Until then the checks
are tested only against mock data.

## Packs

| Pack | Folder | Code | Frameworks | Checks | Status |
| --- | --- | --- | --- | --- | --- |
| IKT-Minimalstandard (Schweiz) – Microsoft Entra ID | [ikt-ms](ikt-ms/README.md) | `TH.IKT` | `ch-ikt-ms` | 6: Entra ID against measures of the IKT-Minimalstandard 2023 | Preview, not released |
| nDSG / DSV (Schweiz) – Microsoft 365 | [ndsg](ndsg/README.md) | `TH.NDSG` | `ch-dsv`, `ch-dsg` | 6: Microsoft 365 settings that support data security under DSG Art. 8 and DSV Art. 3 and 4 | Preview, not released |
| FINMA-RS 2023/1 (Schweiz) – Microsoft 365 | [finma-2023-1](finma-2023-1/README.md) | `TH.FINMA` | `ch-finma-rs-2023-1` | 7: Microsoft 365 settings that support a few technical requirements of FINMA-RS 2023/1 (Rz 64, 65, 76–80) | Preview, not released |

## Install and run

These commands work once a release exists.

    Install-MtPack Timohone/maester-packs-timohone/<folder>
    Connect-Maester
    Invoke-Maester -Pack <code>

The `ndsg` and `finma-2023-1` packs also read the unified audit log from Exchange Online. Connect it with
`Connect-Maester -Service Graph, ExchangeOnline`; without it, Maester skips that check. Each pack's README lists its
licence needs.

Test IDs are `MP.<code>.<number>`, numbered from 1001 in the order tests are added and never reused, such as
`MP.TH.IKT.1001`.

## Repository layout

| Path | Contents |
| --- | --- |
| `<folder>/` | One pack: `maester-pack.json`, `maester-pack.guide.json`, `README.md`, `helpers/`, `tests/` |
| `shared/helpers/` | The check logic and helpers of all packs. Edit them only here; every pack's `helpers/` is a copy |
| `<folder>/tests/` | `suite.json`, `frameworks/<key>.json` (copied from [swiss-controls](https://github.com/Timohone/swiss-controls)) and one `Test.<ID>.ps1` + `Test.<ID>.md` per check; a `Test.<ID>.ps1` holds the test's metadata and calls a shared helper |
| `fixtures/<folder>/<scenario>/` | Mock Graph data: `scenario.json` (the result each test must have), `index.json` and `graph/` |
| `tests/` | Pester tests: the scenarios replayed against each pack, tests of the helpers, and a check that the helper copies match. Not installed with any pack |
| `tools/Sync-Helpers.ps1` | Copies `shared/helpers` into every pack; `-Check` lists copies that differ |
| `tools/Test-Pack.ps1` | The pack checks CI runs, for every pack |
| `tools/Build-Fixtures.ps1` | Writes the Graph fixtures of a pack's scenarios (`-Pack`; `scenario.json` is kept by hand) |

## Develop

```powershell
# 3.1.0 is not stable yet: use the build the packs are tested with, and '[3.1.0,4.0.0)' once it is.
Install-PSResource Maester -Version 3.1.0-rc04 -Prerelease
Install-PSResource Pester
./tools/Sync-Helpers.ps1       # after editing shared/helpers: copy them into every pack (-Check only compares)
./tools/Test-Pack.ps1          # every pack: Test-MtPack valid, Low risk, no findings; framework files match swiss-controls
Invoke-Pester ./tests          # replays every scenario under fixtures/ against its pack
```

Every test ships with mock data: a scenario in which it passes and one in which it fails, both listed in the
scenarios' `expectations`. A test that needs a service other than Graph (its `Service` attribute), such as the
audit log test on Exchange Online, is skipped in replay: it is `Skipped` in every scenario, and
`tests/NonGraphTests.Tests.ps1` runs it with a mocked `Get-MtExo` instead. To work on one test offline:

```powershell
Enable-MtGraphFixture -Mode Replay -Path ./fixtures/ikt-ms -Scenario well-configured
Invoke-MtTest -Path ./ikt-ms
(Get-MtGraphFixtureStatus).Missing   # requests that still need a fixture (New-MtGraphFixture writes one)
Disable-MtGraphFixture
```

To record a scenario from a test tenant (never a production tenant), use the pack's folder name for `<pack>`:

```powershell
Connect-Maester
Enable-MtGraphFixture -Mode Record -Path ./fixtures/<pack> -Scenario <name>
Invoke-MtTest -Path ./<pack>
Disable-MtGraphFixture
```

Use `Invoke-MtTest -Path ./<pack>`, not `Invoke-Maester -Path ./<pack>`: the latter runs the folder as custom tests
without the pack's helpers. To run the whole pack, install it.

Review the sanitised output in `fixtures/<pack>/<name>/` before you commit it. Add `<name>` with its `expectations`
to `scenario.json`. Never commit the `.salt` file; `.gitignore` excludes it.

To update a framework file, copy the published catalogue of swiss-controls and run `./tools/Test-Pack.ps1`:

```powershell
Copy-Item ../swiss-controls/dist/maester/ch-ikt-ms.json ikt-ms/tests/frameworks/ch-ikt-ms.json
```

The fixtures are generated: change a scenario in `tools/Build-Fixtures.ps1`, run it with `-Pack <folder>`, then run
the tests.
Hand-made fixtures use fake IDs starting with `fa4efa4e` and the domain `contoso.onmicrosoft.com`. Never commit a
`.salt` file from a recording.

## Disclaimer

This is not legal advice and not a proof of compliance. A passing check covers only the technical setting it reads,
not whether a measure or requirement is met. DSV Art. 4 (logging) applies only to certain processing. FINMA-RS 2023/1
addresses banks, and securities firms where it applies to them.

## License

The code is [MIT](LICENSE) licensed.

The texts the packs refer to have their own terms:

- DSG, DSV and FINMA-RS 2023/1 are official works and not protected by copyright (Art. 5 URG).
- The IKT-Minimalstandard is © Bundesamt für wirtschaftliche Landesversorgung BWL and licensed under CC BY 4.0.

The packs refer to requirements by ID and describe them in their own words. The full texts are in
[swiss-controls](https://github.com/Timohone/swiss-controls).
