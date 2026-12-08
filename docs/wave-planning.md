# Wave planning (N → 1)

## Group tenants into waves
Score each source tenant from the inventory CSVs:
| Factor | Low (1) | High (3) |
|---|---|---|
| Users | < 25 | > 150 |
| Mailbox data | < 100 GB | > 1 TB |
| SharePoint/Teams | Few sites | Many sites, custom apps |
| Integrations | None | SSO apps, connectors, line-of-business |
| Domains | 1 | Several, shared with others |

- **Wave 1:** one small, low-risk tenant (pilot of the whole process).
- **Middle waves:** 2–3 tenants per weekend, mixed sizes.
- **Last wave:** the most complex tenant, when the team has done the process several times.

## Per-wave checklist
| When | Task |
|---|---|
| T-21 | Inventory signed off; users created in target with `onmicrosoft` UPN; licences assigned |
| T-14 | Migration projects created; pilot users migrated and checked |
| T-7 | Pre-stage pass running; user comms sent; DNS TTLs lowered to 300 |
| T-0 Fri | Freeze; remove domain from source; add + verify in target; MX/autodiscover/SPF switch; full pass |
| T+1 Mon | Floor support; error retry pass |
| T+14 | Source tenant read-only; licences reduced |
| T+30–90 | Source tenant decommissioned (after retention sign-off) |
