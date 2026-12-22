#Requires -Modules Pester
# Replays every fixture set under fixtures/<pack> against each pack (every folder with a maester-pack.json) and checks
# each test's result against the scenario's expectations. Every Graph test of a pack must pass in one scenario and fail
# in another. A test that needs another service (its Service attribute names more than Graph) is skipped in replay,
# so it must be Skipped in every scenario; tests/NonGraphTests.Tests.ps1 proves its Passed and Failed cases. A scenario's
# optional "reason" object maps a test ID to the ReasonCode its result must have.

BeforeDiscovery {
    $root = Join-Path $PSScriptRoot '..'
    $packs = @(Get-ChildItem -Path (Join-Path $root '*/maester-pack.json') | ForEach-Object {
            @{ Pack = $_.Directory.Name; PackPath = $_.Directory.FullName; FixtureRoot = Join-Path $root "fixtures/$($_.Directory.Name)" }
        })
    $scenarios = @(foreach ($pack in $packs) {
            foreach ($dir in Get-ChildItem -LiteralPath $pack.FixtureRoot -Directory -ErrorAction SilentlyContinue) {
                $scenario = Get-Content -LiteralPath (Join-Path $dir.FullName 'scenario.json') -Raw | ConvertFrom-Json
                $pack + @{
                    Name         = $dir.Name
                    Expectations = @($scenario.expectations.PSObject.Properties | ForEach-Object {
                        @{ Id = $_.Name; Expected = $_.Value; Reason = $(if ($scenario.PSObject.Properties['reason']) { "$($scenario.reason.($_.Name))" } else { '' }) }
                    })
                }
            }
        })
}

BeforeAll {
    Import-Module Maester -MinimumVersion 3.1 -ErrorAction Stop
}

Describe '<Pack> scenario <Name>' -ForEach $scenarios {
    BeforeAll {
        Enable-MtGraphFixture -Mode Replay -Path $FixtureRoot -Scenario $Name
        try {
            $rows = @(Invoke-MtTest -Path $PackPath)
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
        # Optional: the scenario's reason names the reason code a result must have, such as why a test was skipped.
        if ($Reason) { $row[0].ReasonCode | Should -Be $Reason -Because "$Id should be $Expected because of $Reason ($($row[0].ReasonDetail))" }
    }

    It 'has a fixture for every Graph request' {
        $missing | Should -BeNullOrEmpty
    }
}

Describe '<Pack> mock data coverage' -ForEach $packs {
    It 'every Graph test passes in one scenario and fails in another; every other test is skipped in all' {
        $results = @{}
        $files = @(Get-ChildItem -LiteralPath $FixtureRoot -Filter scenario.json -Recurse)
        $files.Count | Should -BeGreaterThan 0 -Because "fixtures/$Pack needs scenarios"
        foreach ($file in $files) {
            $expectations = (Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json).expectations
            foreach ($p in $expectations.PSObject.Properties) { $results[$p.Name] = @($results[$p.Name]) + $p.Value }
        }
        $tests = @(Get-MtTest -Path $PackPath)
        $tests.Count | Should -BeGreaterThan 0
        foreach ($test in $tests) {
            $id = $test.Id
            if (@($test.Service | Where-Object { $_ -ne 'Graph' }).Count -gt 0) {
                @($results[$id] | Where-Object { $_ -ne 'Skipped' }) | Should -BeNullOrEmpty -Because "$id needs $($test.Service -join ', '), which replay skips"
                $results[$id] | Should -Not -BeNullOrEmpty -Because "$id needs an expectation in every scenario"
                continue
            }
            $results[$id] | Should -Contain 'Passed' -Because "$id needs a scenario in which it passes"
            $results[$id] | Should -Contain 'Failed' -Because "$id needs a scenario in which it fails"
        }
    }
}
