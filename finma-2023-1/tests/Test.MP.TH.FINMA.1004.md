The tenant has at least two, and at most four, users who permanently hold the Global Administrator role.

FINMA circular 2023/1 **Rz 78** asks that access to critical data follows need-to-know and least privilege, through an authorisation system whose own access is specially protected and regularly reviewed. **Rz 80** sets higher requirements for people with elevated privileges and asks for a current list of them. For the Global Administrator role, which controls the authorisation system of the tenant, that means few standing holders, but never just one; the result lists every holder.

The test counts the **enabled users** that **permanently** hold the role, starting from Maester's `Get-MtRoleMember -Role GlobalAdministrator -MemberStatus Active`:

- PIM-**eligible** assignments are not counted, as they are not standing access. With Entra ID P2 or Governance, **time-bound** active assignments (with an end date) are listed but not counted either.
- A **role-assignable group** that holds the role is replaced by its members; a user who holds the role both directly and through a group counts once.
- **Disabled** accounts are listed but not counted: remove the role from them. If the account state cannot be read, the test ends in an error rather than guessing.
- **Service principals** that hold the role are listed but not counted. When the number of users is in range, the result is **Investigate**: review each of them, as an application with Global Administrator is standing privileged access too. Out of range, the test fails.
- **Guest or external accounts** (`userType` Guest, or `#EXT#` in the user principal name, which also catches converted B2B guests and cross-tenant synced accounts with `userType` Member) are listed and count toward the maximum, but not toward the minimum: they cannot stand in for your own administrators. When the count is otherwise in range, any such holder makes the result **Investigate**. If neither `userType` nor the user principal name can be read, the test ends in an error.

If the tenant's licences or role assignments cannot be read, the test ends in an error: Maester needs the licences to tell whether PIM assignments must be read.

The bounds are the parameters `MinimumCount` (default 2) and `MaximumCount` (default 4), which can be changed in the test settings.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Roles & admins** > **Global Administrator** and review the assignments.
2. Too few: add a second account, for example a cloud-only emergency access account.
3. Remove the role from disabled accounts, and review guest or external accounts and service principals that hold it.
4. Too many: give administrators the least privileged role that fits their work, or (with Entra ID P2) make the assignment **eligible** in Privileged Identity Management.

#### Related links

- [Best practices for Microsoft Entra roles](https://learn.microsoft.com/entra/identity/role-based-access-control/best-practices)
- [Least privileged roles by task](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-by-task)
- [Manage emergency access accounts](https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access)
- [FINMA-RS 2023/1 Operational risks and resilience – banks (FINMA)](https://www.finma.ch/de/~/media/finma/dokumente/dokumentencenter/myfinma/rundschreiben/finma-rs-2023-01-20221207.pdf)

<!--- Results --->
%TestResult%
