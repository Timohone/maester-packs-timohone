function Test-ThIktGuestAccessRestricted {
    [MaesterTest(
        Id                 = 'MP.TH.IKT.1006',
        Title              = 'Guest users have restricted directory access',
        Product            = 'entra',
        Feature            = 'external-identities',
        Area               = 'external-access',
        ResourceType       = 'Tenant',
        Severity           = 'Medium',
        UserImpact         = 'Low',
        ImplementationCost = 'Low',
        Mitre              = ('T1087.004', 'T1069.003'),
        Control            = 'ch-ikt-ms:PR.AC-4',
        Service            = 'Graph',
        Permission         = 'Graph:Scope:Policy.Read.All',
        Author             = 'Timohone'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Role template IDs from the authorizationPolicy resource (Microsoft Graph v1.0).
    $levels = @{
        '2af84b1e-32c8-42b7-82bc-daa82404023b' = 'restricted access (guests see only their own directory objects)'
        '10dae51f-b6af-4016-8d66-8c2a99b929b3' = 'limited access (the default)'
    }
    $roleId = "$((Invoke-MtGraphRequest -RelativeUri 'policies/authorizationPolicy' -ApiVersion v1.0).guestUserRoleId)"

    if ($levels.ContainsKey($roleId)) {
        Add-MtTestResultDetail -Result "Well done. Guest users have $($levels[$roleId])."
        return $true
    }
    $level = if ($roleId -eq 'a0b1b346-4d3e-4e8b-98f8-753987be4970') { 'the same access as member users' } else { "an unknown access level (guestUserRoleId '$roleId')" }
    Add-MtTestResultDetail -Result "Guest users have $level. Restrict them to limited or restricted access in the external collaboration settings."
    return $false
}
