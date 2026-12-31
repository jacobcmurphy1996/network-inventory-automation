# Synthetic effective permissions. A tag match grants access even when it is a mistake.
function Get-SiteReview($Snapshot, $Grant) {
    if ($Grant.orgAdmin -isnot [bool]) { throw 'Unknown organization role' }
    $ids = @($Snapshot.sites.id)
    if (!$ids.Count -or @($ids | Sort-Object -Unique).Count -ne $ids.Count) { throw 'Invalid inventory' }
    foreach ($id in @($Grant.direct) + @($Snapshot.approvedSites)) {
        if (!$id -or $id -notin $ids) { throw 'Unknown site reference' }
    }
    foreach ($tag in $Grant.tags) {
        if ([string]::IsNullOrWhiteSpace($tag) -or $tag -notin $Snapshot.sites.tags) { throw 'Unresolved tag' }
    }
    foreach ($site in $Snapshot.sites) {
        if (!$site.id -or $site.type -notin 'field','corporate') { throw 'Invalid site' }
        $approved = $site.type -eq 'field' -and $site.id -in $Snapshot.approvedSites
        $reason = if ($Grant.orgAdmin) { 'Organization admin' }
            elseif ($site.id -in $Grant.direct) { 'Direct grant' }
            elseif (@($site.tags | Where-Object { $_ -in $Grant.tags }).Count) { 'Tag match' }
            else { 'No grant' }
        $actual = $reason -ne 'No grant'
        [pscustomobject]@{
            Target = $site.id
            Reason = $reason
            Allowed = $actual
            Expected = $approved
            Finding = if ($actual -eq $approved) { 'Matches' } elseif ($actual) { 'Excess access' } else { 'Missing access' }
        }
    }
    [pscustomobject]@{
        Target = 'Manage administrators'
        Reason = 'Organization role'
        Allowed = $Grant.orgAdmin
        Expected = $false
        Finding = if ($Grant.orgAdmin) { 'Excess access' } else { 'Matches' }
    }
}

function Get-ChangeReview($Snapshot, $Scope) {
    foreach ($event in $Snapshot.changes) {
        $match = @($Scope | Where-Object Target -eq $event.site)
        $reason = if ($event.role -ne 'field-support' -or $match.Count -ne 1) { 'Verify scope' }
            elseif (!$match[0].Allowed -or !$match[0].Expected) { 'Investigate out-of-scope change' }
            elseif (!$event.ticket) { 'Confirm change approval' }
            else { 'Compare with change ticket' }
        [pscustomobject]@{Time=$event.time;Site=$event.site;Action=$event.action;Ticket=$event.ticket;Review=$reason}
    }
}

function Test-SiteBaseline($Settings) {
    foreach ($control in 'guestIsolation','segmentation','threatProtection','adminLogging') {
        $value = $Settings.PSObject.Properties[$control]
        [pscustomobject]@{
            Control = $control
            Result = if (!$value -or $value.Value -isnot [bool]) { 'Unknown' }
                elseif ($value.Value) { 'Enabled' } else { 'Review' }
        }
    }
}
