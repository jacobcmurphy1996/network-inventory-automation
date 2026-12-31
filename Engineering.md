# Can field support still change a corporate firewall?

I narrowed Meraki administrator permissions using network tags across an environment of roughly 200 locations. I built firewall templates and centralized Meraki administrative logs. The example below is a reconstructed policy review for three fictional sites. It is not a live Meraki API client.

## Run a control review

From this folder in PowerShell 7.5+ run

~~~powershell
$review = ./Review-Scope.ps1
$review.Before | Format-Table
$review.After | Format-Table
$review.Baseline
$review.Changes
(./Review-Scope.ps1 -SimulateMistag).After
Invoke-Pester ./tests
~~~

The [inventory](samples/scope.json) separates approved sites from grants. The [audit](src/AccessReview.ps1) computes access from organization-wide administration, direct grants and matching tags. It then checks that access against independent policy. A tag copied to headquarters creates an excess grant even if the technician's role stays unchanged.

The baseline checks four illustrative configuration flags. Missing evidence is reported as unknown. Compare flagged changes with the actor, historical site scope and approved change record. A present-day assignment cannot establish permissions at the time of a historical event. The two events are independent review scenarios.

The actual work centralized Meraki administrative logs for review. Our self-hosted UniFi controller did not expose equivalent API data at the time. The [inventory exercise](Demo.ps1) handles inventory only. The lab does not claim equivalent audit coverage, reproduce production firewall rules or implement the full vendor authorization model.
