#Requires -Modules Pester

BeforeAll {
    . (Join-Path $PSScriptRoot '../ikt-ms/helpers/Test-ThCaRequiresMfa.ps1')

    function New-Grant([string] $Operator = 'OR', [string[]] $Controls = @(), [object] $Strength = $null) {
        [pscustomobject]@{ grantControls = [pscustomobject]@{
                operator = $Operator; builtInControls = $Controls; customAuthenticationFactors = @(); termsOfUse = @(); authenticationStrength = $Strength
            }
        }
    }
}

Describe 'Test-ThCaRequiresMfa' {
    It 'is <Expected> for <Case>' -ForEach @(
        @{ Case = 'mfa alone'; Policy = { New-Grant -Controls 'mfa' }; Expected = $true }
        @{ Case = 'an authentication strength'; Policy = { New-Grant -Strength ([pscustomobject]@{ id = 'x' }) }; Expected = $true }
        @{ Case = 'mfa AND compliant device'; Policy = { New-Grant -Operator AND -Controls 'mfa', 'compliantDevice' }; Expected = $true }
        @{ Case = 'mfa OR compliant device'; Policy = { New-Grant -Controls 'mfa', 'compliantDevice' }; Expected = $false }
        @{ Case = 'compliant device alone'; Policy = { New-Grant -Controls 'compliantDevice' }; Expected = $false }
        @{ Case = 'block'; Policy = { New-Grant -Controls 'block' }; Expected = $false }
        @{ Case = 'no grant controls'; Policy = { [pscustomobject]@{ grantControls = $null } }; Expected = $false }
    ) {
        Test-ThCaRequiresMfa -Policy (& $Policy) | Should -Be $Expected
    }
}
