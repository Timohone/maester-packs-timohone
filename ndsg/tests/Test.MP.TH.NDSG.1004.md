Only administrators and users with the **Guest Inviter** role can invite external guests into the tenant. Every guest gets an account with access to what it is shared with, so who may create those accounts is an access decision.

**DSG Art. 8 para. 1** requires appropriate data security through technical and organisational measures. **DSV Art. 3 para. 1 let. a** (access control) asks that only authorised persons reach personal data, and only the data they need. When anyone can invite guests, people outside the organisation can be given access without anyone responsible deciding it.

The test reads `allowInvitesFrom` from the authorization policy:

- **Passed** for `none` (nobody can invite guests) or `adminsAndGuestInviters` (administrators and the Guest Inviter role).
- **Investigate** for `adminsGuestInvitersAndAllMembers`: all member users can invite guests. That can be a deliberate choice; check that it is.
- **Failed** for `everyone` (guests and non-admins can invite too), or any value the test does not know.
- **Error** when the policy has no `allowInvitesFrom`.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **External Identities** > **External collaboration settings**.
2. Under **Guest invite settings**, select **Only users assigned to specific admin roles can invite guest users** (or **No one in the organization can invite guest users**).
3. Assign the **Guest Inviter** role to the people who need to invite guests, and select **Save**.

#### Related links

- [Configure external collaboration settings](https://learn.microsoft.com/entra/external-id/external-collaboration-settings-configure)
- [authorizationPolicy resource type (allowInvitesFrom)](https://learn.microsoft.com/graph/api/resources/authorizationpolicy)
- [DSG, SR 235.1 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/491/de)
- [DSV, SR 235.11 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/568/de)

<!--- Results --->
%TestResult%
