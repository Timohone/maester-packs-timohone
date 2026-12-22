#Requires -Modules Pester
# Replays every fixture set under fixtures/ikt-ms against the ikt-ms pack and checks each test's result against
# the scenario's expectations. Every test of the pack must pass in one scenario and fail in another.

BeforeDiscovery {
    $fixtureRoot = Join-Path $PSScriptRoot '../fixtures/ikt-ms'
    $scenarios = @(Get-ChildItem -LiteralPath $fixtureRoot -Directory | ForEach-Object {
            $scenario = Get-Content -LiteralPath (Join-Path $_.FullName 'scenario.json') -Raw | ConvertFrom-Json
            @{
                Name         = $_.Name
                Expectations = @($scenario.expectations.PSObject.Properties | ForEach-Object { @{ Id = $_.Name; Expected = $_.Value } })
            }
        })
}

BeforeAll {
    Import-Module Maester -MinimumVersion 3.1 -ErrorAction Stop
    $script:fixtureRoot = (Resolve-Path (Join-Path $PSScriptRoot '../fixtures/ikt-ms')).Path
    $script:packPath = (Resolve-Path (Join-Path $PSScriptRoot '../ikt-ms') -ErrorAction Stop).Path
}

Describe 'ikt-ms scenario <Name>' -ForEach $scenarios {
    BeforeAll {
        Enable-MtGraphFixture -Mode Replay -Path $fixtureRoot -Scenario $Name
        try {
            $rows = @(Invoke-MtTest -Path $packPath)
            $missing = @((Get-MtGraphFixtureStatus).Missing)
        } finally {
            Disable-MtGraphFixture
        }
    }

    It 'has expectations' {
        $Expectations.Count | Should -BeGreaterThan 0
    }

    It '<Id> is <Expected>' -ForEach $Expectations {
        $row = @($rows | Where-Object Id -EQ $Id)
        $row.Count | Should -Be 1 -Because "the run should have one row for $Id"
        $because = "$Id should be $Expected ($($row[0].ReasonCode) $($row[0].ReasonDetail))"
        $row[0].Result | Should -Be $Expected -Because $because
    }

    It 'has a fixture for every Graph request' {
        $missing | Should -BeNullOrEmpty
    }
}

Describe 'ikt-ms mock data coverage' {
    It 'every test passes in one scenario and fails in another' {
        $results = @{}
        foreach ($file in Get-ChildItem -LiteralPath $fixtureRoot -Filter scenario.json -Recurse) {
            $expectations = (Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json).expectations
            foreach ($p in $expectations.PSObject.Properties) { $results[$p.Name] = @($results[$p.Name]) + $p.Value }
        }
        $ids = @(Get-MtTest -Path $packPath | ForEach-Object Id)
        $ids.Count | Should -BeGreaterThan 0
        foreach ($id in $ids) {
            $results[$id] | Should -Contain 'Passed' -Because "$id needs a scenario in which it passes"
            $results[$id] | Should -Contain 'Failed' -Because "$id needs a scenario in which it fails"
        }
    }
}
