Describe 'Field support scope' {
    BeforeEach {
        Set-StrictMode -Version Latest
        $ErrorActionPreference = 'Stop'
        $root = Join-Path $PSScriptRoot '..'
        . "$root/src/AccessReview.ps1"
        $s = Get-Content "$root/samples/scope.json" -Raw | ConvertFrom-Json
    }
    It 'preserves assigned access and removes three excessive grants' {
        $r = & "$root/Review-Scope.ps1"
        if (@($r.Before | Where-Object Finding -eq 'Excess access').Count -ne 3 -or
            @($r.After | Where-Object Allowed).Count -ne 1 -or !$r.After[0].Allowed) { throw 'Scope drift' }
    }
    It 'detects a matching tag mistakenly applied to HQ' {
        $r = & "$root/Review-Scope.ps1" -SimulateMistag
        if ($r.After[1].Finding -ne 'Excess access' -or !$r.After[1].Allowed) { throw 'False assurance' }
    }
    It 'finds residual direct grants' {
        $s.after.direct = @('south')
        if (@(Get-SiteReview $s $s.after)[2].Finding -ne 'Excess access') { throw 'Direct access' }
    }
    It 'detects lost support coverage' {
        $s.after.tags = @()
        if (@(Get-SiteReview $s $s.after)[0].Finding -ne 'Missing access') { throw 'Stranded site' }
    }
    It 'rejects an unknown tag' {
        $s.after.tags = @('unknown')
        $msg = ''
        try { Get-SiteReview $s $s.after } catch { $msg = $_.Exception.Message }
        if ($msg -ne 'Unresolved tag') { throw 'Unknown scope' }
    }
    It 'does not infer successful controls from missing configuration' {
        $s.baseline.adminLogging = $null
        $s.baseline.guestIsolation = $false
        $r = @(Test-SiteBaseline $s.baseline)
        if ($r[0].Result -ne 'Review' -or $r[3].Result -ne 'Unknown') { throw 'Coverage' }
    }
    It 'investigates corporate changes even if a tag permits them' {
        $r = & "$root/Review-Scope.ps1" -SimulateMistag
        if ($r.Changes[1].Review -ne 'Investigate out-of-scope change') { throw 'Policy bypass' }
    }
    It 'requests supporting evidence for a missing ticket' {
        $s.changes[0].ticket = $null
        $scope = @(Get-SiteReview $s $s.after)
        if (@(Get-ChangeReview $s $scope)[0].Review -ne 'Confirm change approval') { throw 'Ticket' }
    }
}
