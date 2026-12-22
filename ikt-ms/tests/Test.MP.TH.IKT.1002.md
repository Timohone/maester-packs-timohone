Accounts with the Global Administrator role sign in with multifactor authentication (MFA), so a stolen password alone does not hand over control of the tenant.

The IKT-Minimalstandard measure **PR.AC-7** asks that users, devices and other assets are authenticated in a way that fits the risk of the access. Administrator accounts carry the highest risk, so they need MFA even where other users might not yet.

The test passes when any of these holds:

- **security defaults** are on (free with every tenant), or
- an **enabled** Conditional Access policy (Entra ID P1) includes **all users**, or the **Global Administrator** role, and requires **MFA** or an **authentication strength** that satisfies MFA.

The policy must target **all cloud apps** and apply to every sign-in, with the same rules as MP.TH.IKT.1001: no excluded apps or application filter, no risk, platform, location, device or authentication flow condition, and all client apps. A policy that **excludes the Global Administrator role** does not count. With several grant controls joined by **OR**, each must be MFA. Report-only policies do not count.

Excluded users, groups and guests (such as emergency access accounts) are listed in the result so you can confirm each one is intended.

#### Remediation action

Without Entra ID P1:

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Overview** > **Properties** > **Manage security defaults** and set **Security defaults** to **Enabled**.

With Entra ID P1 or P2:

1. Go to **Protection** > **Conditional Access** > **Policies** and create a policy, for example from the template **Require phishing-resistant multifactor authentication for administrators**.
2. Under **Users**, include **Directory roles** with at least **Global Administrator** (better: all privileged roles), and exclude your emergency access accounts.
3. Target **All resources (formerly all cloud apps)**, and under **Grant** choose **Require multifactor authentication** or an authentication strength.
4. Set **Enable policy** to **On**.

#### Related links

- [Require MFA for administrators with Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/policy-old-require-mfa-admin)
- [Security defaults in Microsoft Entra ID](https://learn.microsoft.com/entra/fundamentals/security-defaults)
- [Manage emergency access accounts](https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access)
- [IKT-Minimalstandard (BACS)](https://www.bacs.admin.ch/de/ikt-minimalstandard)

<!--- Results --->
%TestResult%
