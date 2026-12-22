SharePoint and OneDrive do not allow **Anyone** links: links that open a file or folder without sign-in. Whoever has such a link, including anyone it is forwarded to, can open the content, and nobody can tell afterwards who did.

**DSG Art. 8 para. 1** requires appropriate data security through technical and organisational measures. **DSV Art. 3 para. 1 let. a** (access control) asks that only authorised persons reach personal data, and **DSV Art. 3 para. 3 let. b** (disclosure control) that it can be verified to whom personal data is disclosed. An anonymous link defeats both: the recipient is not identified.

The test reads the tenant-level `sharingCapability` of the SharePoint settings. The tenant level is the ceiling for OneDrive and for every site, which can only be as permissive or less:

- **Passed** for `disabled` (no external sharing), `existingExternalUserSharingOnly` (existing guests only) or `externalUserSharingOnly` (new and existing guests, who must sign in or enter a verification code).
- **Failed** for `externalUserAndGuestSharing` (Anyone links allowed).
- **Skipped** when the settings cannot be read (403 or 404): the tenant has no SharePoint Online, or the identity lacks `SharePointTenantSettings.Read.All` (Global Reader or SharePoint Administrator when signed in as a user).
- **Error** when `sharingCapability` is missing or has a value the test does not know.

The test does not check sharing with guests, which can be legitimate; sharing to guests is recorded in the audit log.

#### Remediation action

1. In the [SharePoint admin center](https://admin.microsoft.com/sharepoint), go to **Policies** > **Sharing**.
2. Under **External sharing**, move the **SharePoint** slider to **New and existing guests** or lower. OneDrive follows (it cannot be more permissive than SharePoint).
3. Select **Save**. Existing Anyone links stop working.

#### Related links

- [Manage sharing settings for SharePoint and OneDrive](https://learn.microsoft.com/sharepoint/turn-external-sharing-on-or-off)
- [sharepointSettings resource type (sharingCapability)](https://learn.microsoft.com/graph/api/resources/sharepointsettings)
- [DSG, SR 235.1 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/491/de)
- [DSV, SR 235.11 (Fedlex)](https://www.fedlex.admin.ch/eli/cc/2022/568/de)

<!--- Results --->
%TestResult%
