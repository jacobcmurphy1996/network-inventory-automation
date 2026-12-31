#Requires -Version 7.5
param([switch]$SimulateMistag)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/src/AccessReview.ps1"
$sample = Get-Content "$PSScriptRoot/samples/scope.json" -Raw | ConvertFrom-Json
if ($SimulateMistag) { $sample.sites[1].tags += 'support-north' }
$before = @(Get-SiteReview $sample $sample.before)
$after = @(Get-SiteReview $sample $sample.after)
[pscustomobject]@{
    Before = $before
    After = $after
    Baseline = @(Test-SiteBaseline $sample.baseline)
    Changes = @(Get-ChangeReview $sample $after)
}
