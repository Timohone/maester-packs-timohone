function Test-ThIktAdminMfa {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1002',
        Title              = 'Administrators must use multifactor authentication',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'privileged-access',
        ResourceType       = 'Tenant',
        Severity           = 'Critical',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1078.004', 'T1110'),
        Control            = 'ch-ikt-ms:PR.AC-7',
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so administrators must use multifactor authentication at every sign-in.'
        return $true
    }

    $globalAdministrator = '62e90394-69f5-4237-9190-012177145e10'
    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            (Test-ThCaAppliesToAll -Policy $_ -RoleId $globalAdministrator) -and
            (Test-ThCaRequiresMfa -Policy $_)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy requires multifactor authentication ' +
            'for the Global Administrator role (or all users, without excluding that role) and all cloud apps without further ' +
            'conditions. Report-only policies, and policies limited to certain apps, risk levels, platforms, locations, ' +
            'devices, client apps or authentication flows, do not count.')
        return $false
    }

    $result = Format-ThCaPolicyResult -Policy $policies -LicenceVerified $ca.LicenceVerified `
        -Intro 'Well done. These enabled Conditional Access policies require multifactor authentication for Global Administrators:'
    Add-MtTestResultDetail -Result $result
    return $true
}
