Legacy authentication protocols (such as POP, IMAP, SMTP AUTH and older Exchange ActiveSync clients) cannot perform multifactor authentication. As long as they work, an attacker with a password can bypass MFA, which is why password spraying targets them.

FINMA circular 2023/1 **Rz 64** asks institutions to protect their ICT and critical electronic data against cyber attacks with appropriate measures. Sign-in protocols that cannot do MFA leave a way in with a password alone, which password spraying exploits, so blocking them is part of that protection.

The test passes when either:

- **security defaults** are on (they block legacy authentication), or
- an **enabled** Conditional Access policy (Entra ID P1) includes **all users** and **all cloud apps**, targets the client apps **Exchange ActiveSync clients** and **Other clients**, and **blocks access**.

The policy must apply to every sign-in of those clients: no excluded apps or application filter, no risk, platform, location, device or authentication flow condition. A policy that blocks legacy authentication only outside trusted locations does not count. Report-only policies do not count.

Excluded users, groups, roles and guests are listed in the result so you can confirm each one is intended.

#### Remediation action

Without Entra ID P1:

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Overview** > **Properties** > **Manage security defaults** and set **Security defaults** to **Enabled**.

With Entra ID P1 or P2:

1. Check the sign-in logs for sign-ins with legacy client apps and move those users and devices to modern authentication.
2. Go to **Protection** > **Conditional Access** > **Policies** and create a policy, for example from the template **Block legacy authentication**.
3. Include **All users** (exclude only accounts that must still use legacy authentication, temporarily), target **All resources**, and under **Conditions** > **Client apps** select **Exchange ActiveSync clients** and **Other clients**.
4. Under **Grant**, choose **Block access**, and set **Enable policy** to **On**.

#### Related links

- [Block legacy authentication with Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/policy-block-legacy-authentication)
- [Security defaults in Microsoft Entra ID](https://learn.microsoft.com/entra/fundamentals/security-defaults)
- [FINMA-RS 2023/1 Operational risks and resilience – banks (FINMA)](https://www.finma.ch/de/~/media/finma/dokumente/dokumentencenter/myfinma/rundschreiben/finma-rs-2023-01-20221207.pdf)

<!--- Results --->
%TestResult%
