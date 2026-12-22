function Test-ThIktLegacyAuthBlocked {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1003',
        Title              = 'Legacy authentication is blocked',
        Product            = 'entra',
        Feature            = 'conditional-access',
        Area               = 'authentication',
        ResourceType       = 'Tenant',
        Severity           = 'High',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1110.003', 'T1078'),
        Control            = ('ch-ikt-ms:PR.AC-3', 'ch-ikt-ms:PR.AC-7'),
        Service            = 'Graph',
        Permission         = ('Graph:Scope:Policy.Read.All',
            'Graph:Scope:LicenseAssignment.Read.All | Graph:Scope:Organization.Read.All | Graph:Scope:Directory.Read.All'),
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if ((Get-ThSecurityDefault).isEnabled) {
        Add-MtTestResultDetail -Result 'Well done. Security defaults are on, so legacy authentication is blocked for all users.'
        return $true
    }

    $ca = Get-ThEnabledCaPolicy
    $policies = @($ca.Policies | Where-Object {
            $types = @($_.conditions.clientAppTypes)
            @($_.conditions.users.includeUsers) -contains 'All' -and
            ($types -contains 'all' -or ($types -contains 'exchangeActiveSync' -and $types -contains 'other')) -and
            @($_.grantControls.builtInControls) -contains 'block' -and
            (Test-ThCaAppliesToAll -Policy $_ -IgnoreClientAppTypes)
        })

    if ($policies.Count -eq 0) {
        Add-MtTestResultDetail -Result ('Security defaults are off, and no enabled Conditional Access policy blocks the client apps ' +
            '"Exchange ActiveSync clients" and "Other clients" for all users and all cloud apps without further conditions. ' +
            'Report-only policies, and policies limited to certain apps, risk levels, platforms, locations, devices or ' +
            'authentication flows, do not count.')
        return $false
    }

    $result = Format-ThCaPolicyResult -Policy $policies -LicenceVerified $ca.LicenceVerified `
        -Intro 'Well done. These enabled Conditional Access policies block legacy authentication for all users:'
    Add-MtTestResultDetail -Result $result
    return $true
}
