Every user signs in with multifactor authentication (MFA), so a stolen or guessed password alone does not give access.

**DSG Art. 8 para. 1** requires controllers and processors to secure personal data appropriately to the risk, through technical and organisational measures. **DSV Art. 3 para. 1 let. c** (user control) makes this concrete: unauthorised persons must not be able to use automated processing systems over data transmission facilities. A password alone does not keep an attacker out of a cloud tenant; MFA for every user is the baseline measure for that.

The test passes when either:

- **security defaults** are on (free with every tenant), or
- an **enabled** Conditional Access policy (Entra ID P1) includes **all users** and **all cloud apps** and requires **MFA** or an **authentication strength** that satisfies MFA.

The policy must apply to every sign-in: no excluded apps and no application filter, no sign-in, user or insider risk condition, no platform, location, device or device state condition, no authentication flow condition, and all client apps (or both browser and mobile apps and desktop clients). With several grant controls joined by **OR**, each of them must be MFA. Report-only policies do not count, because they enforce nothing.

When the tenant's licences cannot be read, the test decides from the policies alone and says in the result that enforcement (Entra ID P1) is not confirmed.

A policy may exclude emergency access accounts, groups, roles or guests; the exclusions are listed in the result so you can confirm each one is intended.

#### Remediation action

Without Entra ID P1:

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Overview** > **Properties** > **Manage security defaults**.
2. Set **Security defaults** to **Enabled**.

With Entra ID P1 or P2:

1. In the Microsoft Entra admin center, go to **Protection** > **Conditional Access** > **Policies** and create a policy, for example from the template **Require multifactor authentication for all users**.
2. Include **All users**, exclude your emergency access accounts, and target **All resources (formerly all cloud apps)**.
3. Under **Grant**, choose **Require multifactor authentication** or an authentication strength.
4. Set **Enable policy** to **On** once you have checked the sign-in logs in report-only mode.

#### Related links

- [Security defaults in Microsoft Entra ID](https://learn.microsoft.com/entra/fundamentals/security-defaults)
- [Require MFA for all users with Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/policy-all-users-mfa-strength)
- [DSG, SR 235.1 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/491/de)
- [DSV, SR 235.11 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/568/de)

<!--- Results --->
%TestResult%
