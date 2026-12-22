# Changelog

## Unreleased

Preview. No pack is released yet; all three are at version 0.1.0.

- Three packs: `ikt-ms`, `ndsg`, `finma-2023-1`.
- The check logic is shared: it lives in `shared/helpers/` and `tools/Sync-Helpers.ps1` copies it into each pack. CI runs `-Check`.
- Guest (B2B) Global Administrators count toward the maximum but not the minimum of MP.TH.IKT.1004 and MP.TH.FINMA.1004, and make an otherwise passing result Investigate.

### finma-2023-1 0.1.0

- **MP.TH.FINMA.1001** All users must use multifactor authentication (`ch-finma-rs-2023-1:rz-64`, `ch-finma-rs-2023-1:rz-78`)
- **MP.TH.FINMA.1002** Administrators must use multifactor authentication (`ch-finma-rs-2023-1:rz-80`)
- **MP.TH.FINMA.1003** Legacy authentication is blocked (`ch-finma-rs-2023-1:rz-64`)
- **MP.TH.FINMA.1004** Two to four permanent Global Administrators (`ch-finma-rs-2023-1:rz-78`, `ch-finma-rs-2023-1:rz-80`); holders with a guest or external account (userType Guest or #EXT# in the UPN) count toward the maximum but not the minimum, and make an otherwise passing result Investigate
- **MP.TH.FINMA.1005** Users cannot consent to applications on their own (`ch-finma-rs-2023-1:rz-78`)
- **MP.TH.FINMA.1006** SharePoint and OneDrive do not allow anonymous links (`ch-finma-rs-2023-1:rz-76`, `ch-finma-rs-2023-1:rz-78`)
- **MP.TH.FINMA.1007** The unified audit log is turned on (`ch-finma-rs-2023-1:rz-65`, `ch-finma-rs-2023-1:rz-77`)

### ndsg 0.1.0

- **MP.TH.NDSG.1001** All users must use multifactor authentication (`ch-dsv:art-3.abs-1.lit-c`, `ch-dsg:art-8.abs-1`)
- **MP.TH.NDSG.1002** Legacy authentication is blocked (`ch-dsv:art-3.abs-1.lit-c`, `ch-dsg:art-8.abs-1`)
- **MP.TH.NDSG.1003** Users cannot consent to applications on their own (`ch-dsv:art-3.abs-1.lit-a`, `ch-dsv:art-3.abs-3.lit-b`, `ch-dsg:art-8.abs-1`)
- **MP.TH.NDSG.1004** Only administrators and guest inviters can invite guests (`ch-dsv:art-3.abs-1.lit-a`, `ch-dsg:art-8.abs-1`)
- **MP.TH.NDSG.1005** SharePoint and OneDrive do not allow anonymous links (`ch-dsv:art-3.abs-1.lit-a`, `ch-dsv:art-3.abs-3.lit-b`, `ch-dsg:art-8.abs-1`)
- **MP.TH.NDSG.1006** The unified audit log is turned on (`ch-dsv:art-3.abs-3.lit-a`, `ch-dsv:art-3.abs-3.lit-c`, `ch-dsv:art-4.abs-1`, `ch-dsg:art-8.abs-1`)

### ikt-ms 0.1.0

- **MP.TH.IKT.1001** All users must use multifactor authentication (`ch-ikt-ms:PR.AC-7`)
- **MP.TH.IKT.1002** Administrators must use multifactor authentication (`ch-ikt-ms:PR.AC-7`)
- **MP.TH.IKT.1003** Legacy authentication is blocked (`ch-ikt-ms:PR.AC-3`, `ch-ikt-ms:PR.AC-7`)
- **MP.TH.IKT.1004** Two to four permanent Global Administrators (`ch-ikt-ms:PR.AC-4`); holders with a guest or external account (userType Guest or #EXT# in the UPN) count toward the maximum but not the minimum, and make an otherwise passing result Investigate
- **MP.TH.IKT.1005** Users cannot consent to applications on their own (`ch-ikt-ms:PR.AC-1`)
- **MP.TH.IKT.1006** Guest users have restricted directory access (`ch-ikt-ms:PR.AC-4`)
