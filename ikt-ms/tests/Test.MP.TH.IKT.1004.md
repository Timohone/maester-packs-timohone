The tenant has at least two, and at most four, users who permanently hold the Global Administrator role.

The IKT-Minimalstandard measure **PR.AC-4** asks that access rights follow least privilege and separation of duties. For the most powerful role in the tenant, that means few standing holders, but never just one: with a single Global Administrator, losing that account can lock everyone out.

The test counts the **active** members of the Global Administrator role, as Maester's `Get-MtRoleMember -Role GlobalAdministrator -MemberStatus Active` returns them:

- With Entra ID P2 or Governance, PIM-**eligible** assignments and temporarily activated eligible roles are not counted, as they are not standing access.
- A **role-assignable group** that holds the role is replaced by its members; a user who holds the role both directly and through a group counts once.
- Only **users** are counted, including emergency access accounts. **Service principals** that hold the role are listed in the result but not counted: review each of them, as an application with Global Administrator is standing privileged access too.

If the tenant's licences or role assignments cannot be read, the test ends in an error rather than guessing: Maester needs the licences to tell whether PIM assignments must be read.

The bounds are the parameters `MinimumCount` (default 2) and `MaximumCount` (default 4), which can be changed in the test settings.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Roles & admins** > **Global Administrator** and review the assignments.
2. Too few: add a second account, for example a cloud-only emergency access account.
3. Too many: give administrators the least privileged role that fits their work, or (with Entra ID P2) make the assignment **eligible** in Privileged Identity Management.

#### Related links

- [Best practices for Microsoft Entra roles](https://learn.microsoft.com/entra/identity/role-based-access-control/best-practices)
- [Least privileged roles by task](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-by-task)
- [Manage emergency access accounts](https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access)
- [IKT-Minimalstandard (BACS)](https://www.bacs.admin.ch/de/ikt-minimalstandard)

<!--- Results --->
%TestResult%
