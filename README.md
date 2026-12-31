# Network security governance across 200 locations

Helpdesk staff and field technicians needed to resolve local network problems across roughly **200 locations**. Their organization-wide Meraki privileges also let them change corporate firewalls, exposing other sites to mistakes made during routine support.

**I restricted administration to authorized field networks using Meraki tags.** The teams kept full control of their assigned sites while losing corporate and organization-wide privileges. I also centralized Meraki administrative logs so security could review who changed settings.

**[Launch the interactive demo](https://jacobcmurphy1996.github.io/network-inventory-automation/)** · 2 minutes · [My role](#my-role) · [Technical evidence](#technical-evidence)

## Walkthrough

1. Compare four administrative tasks before and after the access change.
2. Simulate a field tag on the corporate firewall. Compare expected access with actual grants and correct the mismatch without removing local support.
3. Explore the firewall baseline and the handoff between security, network engineering and field support.
4. Switch between Meraki and self-hosted UniFi to see which administrative changes could be investigated in Sentinel.

## My role

I created Meraki firewall templates and built API tooling for centralized administrative logging. I also operated and helped troubleshoot my manager’s Cisco AnyConnect provisioning script. Network engineering completed VPN setup and later expanded the security policies. Security retained access primarily for audits.

## Technical evidence

[Review the PowerShell audit](src/AccessReview.ps1) · [Inspect the eight tests](tests/AccessReview.Tests.ps1) · [Run the offline lab](Engineering.md)

| Area | What the walkthrough shows |
| --- | --- |
| Administrative access | A simulated comparison of network tag scope and organization-wide privileges |
| Meraki | Fictional examples of the administrative changes collected for Sentinel review |
| Self-hosted UniFi | Our controller did not expose the required administrative logs through its API at the time. Missing events cannot rule out changes. |

The [PowerShell inventory lab](Demo.ps1) is a separate synthetic exercise in reconciling device records. It is not the production audit collector. The trust flag is simulated and no live certificate validation occurs.

## Run locally

Open [index.html](index.html) offline. Run the optional inventory checks in PowerShell 7 with `pwsh -NoProfile -File ./Demo.ps1 -Verify`.
