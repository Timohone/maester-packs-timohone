Users cannot grant applications access to the organisation's data on their own. Consent phishing (a malicious app asking a user for access to mail or files) then needs an administrator to approve it.

FINMA circular 2023/1 **Rz 78** asks that only people who need it for their tasks get access to critical data, through an authorisation system that is reviewed. An application a user consents to gets its own access to mail and files, outside that system and its review.

The test reads the authorization policy (`defaultUserRolePermissions.permissionGrantPoliciesAssigned`):

- **Passed** when no app consent policy for users (`ManagePermissionGrantsForSelf.*`) is assigned: users cannot consent.
- **Investigate** when only `ManagePermissionGrantsForSelf.microsoft-user-default-low` is assigned: users can consent to apps from verified publishers, for permissions classified as low impact. Whether that is acceptable depends on which permissions you classified.
- **Failed** for any other policy: `microsoft-user-default-legacy` (any app, any permission that does not need an administrator), `microsoft-user-default-recommended` ("let Microsoft manage your consent settings", whose scope Microsoft can change), or a custom app consent policy.

Consent by group or team owners for their own resources (`ManagePermissionGrantsForOwnedResource.*`) is not part of this test.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Identity** > **Applications** > **Enterprise apps** > **Consent and permissions** > **User consent settings**.
2. Under **User consent for applications**, select **Do not allow user consent**.
3. Turn on the **admin consent workflow** so users can ask for an app to be reviewed.

#### Related links

- [Configure how users consent to applications](https://learn.microsoft.com/entra/identity/enterprise-apps/configure-user-consent)
- [Configure the admin consent workflow](https://learn.microsoft.com/entra/identity/enterprise-apps/configure-admin-consent-workflow)
- [FINMA-RS 2023/1 Operational risks and resilience – banks (FINMA)](https://www.finma.ch/de/~/media/finma/dokumente/dokumentencenter/myfinma/rundschreiben/finma-rs-2023-01-20221207.pdf)

<!--- Results --->
%TestResult%
