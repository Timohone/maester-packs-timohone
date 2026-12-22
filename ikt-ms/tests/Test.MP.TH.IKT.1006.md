Guest users see less of the directory than members: they cannot browse users, groups and their memberships as if they were employees.

The IKT-Minimalstandard measure **PR.AC-4** asks that access rights follow least privilege. External guests need access to what they collaborate on, not a view of the whole organisation.

The test reads `guestUserRoleId` from the authorization policy:

- **Passed** for **restricted access** (`2af84b1e-32c8-42b7-82bc-daa82404023b`, guests see only their own directory objects) or **limited access** (`10dae51f-b6af-4016-8d66-8c2a99b929b3`, the default).
- **Failed** for **same access as member users** (`a0b1b346-4d3e-4e8b-98f8-753987be4970`), or any value it does not know.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **External Identities** > **External collaboration settings**.
2. Under **Guest user access**, select **Guest user access is restricted to properties and memberships of their own directory objects** (most restrictive) or **Guest users have limited access to properties and memberships of directory objects**.
3. Select **Save**.

#### Related links

- [Restrict guest access permissions](https://learn.microsoft.com/entra/identity/users/users-restrict-guest-permissions)
- [Default user permissions in Microsoft Entra ID](https://learn.microsoft.com/entra/fundamentals/users-default-permissions)
- [IKT-Minimalstandard (BACS)](https://www.bacs.admin.ch/de/ikt-minimalstandard)

<!--- Results --->
%TestResult%
