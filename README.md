# Maester Packs by Timohone

[Maester Packs](https://maester.dev/docs/packs) that check Microsoft 365 configuration against Swiss regulations and
standards. Every pack needs Maester 3.1 or later.

## Packs

| Pack | Folder | Code | Checks |
| --- | --- | --- | --- |
| IKT-Minimalstandard (Schweiz) – Microsoft Entra ID | [ikt-ms](ikt-ms/README.md) | `TH.IKT` | Entra ID against measures of the IKT-Minimalstandard 2023 |

## Install and run

    Install-MtPack Timohone/maester-packs-timohone/<folder>
    Connect-Maester
    Invoke-Maester -Pack <code>

Test IDs are `MP.<code>.<number>`, numbered from 1001 in the order tests are added and never reused, such as
`MP.TH.IKT.1001`.

## Repository layout

| Path | Contents |
| --- | --- |
| `<folder>/` | One pack: `maester-pack.json`, `maester-pack.guide.json`, `README.md`, `helpers/`, `tests/` |
| `<folder>/tests/` | `suite.json`, `frameworks/<key>.json` (copied from [swiss-controls](https://github.com/Timohone/swiss-controls)) and one `Test.<ID>.ps1` + `Test.<ID>.md` per check |
| `fixtures/<folder>/<scenario>/` | Mock Graph data: `scenario.json` (the result each test must have), `index.json` and `graph/` |
| `tests/` | Pester tests: the scenarios replayed against each pack, and tests of the helpers. Not installed with any pack |
| `tools/Test-Pack.ps1` | The pack checks CI runs |
| `tools/Build-Fixtures.ps1` | Writes the Graph fixtures of the ikt-ms scenarios (`scenario.json` is kept by hand) |

## Develop

```powershell
Install-PSResource Maester, Pester
./tools/Test-Pack.ps1          # Test-MtPack: valid, Low risk, no findings; framework file matches swiss-controls
Invoke-Pester ./tests          # replays every scenario under fixtures/ against the pack
```

Every test ships with mock data: a scenario in which it passes and one in which it fails, both listed in the
scenarios' `expectations`. To work on one test offline:

```powershell
Enable-MtGraphFixture -Mode Replay -Path ./fixtures/ikt-ms -Scenario well-configured
Invoke-MtTest -Path ./ikt-ms
(Get-MtGraphFixtureStatus).Missing   # requests that still need a fixture (New-MtGraphFixture writes one)
Disable-MtGraphFixture
```

The ikt-ms fixtures are generated: change a scenario in `tools/Build-Fixtures.ps1`, run it, then run the tests.
Hand-made fixtures use fake IDs starting with `fa4efa4e` and the domain `contoso.onmicrosoft.com`. Never commit a
`.salt` file from a recording.

## License

[MIT](LICENSE)
