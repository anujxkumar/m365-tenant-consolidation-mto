# Tenant consolidation (N → 1) with a multitenant organization for a data-residency tenant

> **Use this when:** an organization grew by acquisition and runs several M365 tenants that must become one, except one business unit that must keep its data in-region (e.g. the EU) but still collaborate as one company.
> **Platforms:** Microsoft 365, Entra ID cross-tenant sync / MTO, Intune, a third-party migration tool, Slack → Teams  ·  **Effort:** ~10-week program  ·  **Risk:** High

## Repository contents
| Path | What it is |
|---|---|
| [`docs/mto-step-by-step.md`](docs/mto-step-by-step.md) | Create the multitenant organization, join the second tenant, cross-tenant sync, what users see |
| [`docs/wave-planning.md`](docs/wave-planning.md) | Grouping N source tenants into waves; per-wave checklist |
| [`docs/slack-to-teams.md`](docs/slack-to-teams.md) | Channel mapping, export options, what can't move |
| [`scripts/Get-TenantInventory.ps1`](scripts/Get-TenantInventory.ps1) | One-shot inventory per source tenant (users, licences, mailboxes, groups, Teams, domains) to CSV |
| [`scripts/Get-MtoStatus.ps1`](scripts/Get-MtoStatus.ps1) | Read MTO membership and cross-tenant access partners via Graph |
| [`templates/sow-outline.md`](templates/sow-outline.md) | Statement-of-work outline for a consolidation project |


---

## 1. Overview & scope

```mermaid
flowchart LR
  T1[Tenant 1] --> C
  T2[Tenant 2] --> C
  T3[Tenant 3] --> C
  T4[Tenant 4] --> C
  C[Central tenant] <-->|"Multitenant organization<br/>(cross-tenant access + sync)"| R["Regional tenant (EU)<br/>stays separate"]
  S[Slack workspace] -. optional .-> R
```

| Part | Name | Commercial basis |
|---|---|---|
| A | Discovery & design | **Fixed**. Produces the validated execution plan and confirms Part B hours |
| B | Consolidation execution | **Estimate**, re-validated after A; variance > ±10% goes through change request |
| C | Slack → Teams (optional) | Add-on |
| D | M365 security baseline (optional) | Applied to both remaining tenants **before** the first user moves |

Pricing discovery separately from execution protects both sides: nobody commits to execution hours before the counts are real.

---

## 2. Review / discovery (Part A)

### Scripted inventory per tenant
| Area | Collect |
|---|---|
| Identity | Users, guests, licenses, admin roles, MFA/CA policies |
| Mail | Mailboxes, shared mailboxes, sizes, archives, DLs, mail-dependent systems (scanners, apps) |
| Collaboration | Teams (incl. private/shared channels), SharePoint sites, OneDrive sizes |
| Devices | **Join state** (Entra-joined / hybrid / registered), Intune enrollment, compliance policies |
| Apps | Enterprise apps with SSO/SCIM, Power Platform assets, third-party integrations |
| Domains | Every domain, where DNS is hosted, who can change it |
| Residency | Data location of each tenant (confirm the regional tenant really is in-region) |

### Questions
1. Which tenant becomes the **central** tenant, and why (license, size, residency)?
2. Is the "~80% of devices are Entra-joined" assumption true? **Verify with a report.** Device moves are the costliest part.
3. Which business apps break when the UPN/tenant changes?
4. Slack: direct messages archived or migrated? Where must the archive live?

### Output
A **Discovery Report**: counts, risks, tooling choice, cutover approach, **pilot group**, wave plan, validated Part B hours.

---

## 3. Planning

### Design decisions
| Decision | Choice | Reason |
|---|---|---|
| Regional tenant | **Not migrated**; joined via MTO | Keeps the data in-region, avoids a residency violation |
| Collaboration across tenants | Cross-tenant access settings (trust MFA + compliant devices both ways) + cross-tenant sync (members, not guests) + people search | Users find each other in Teams/Outlook without double sign-in |
| Security | One baseline designed once and applied to both tenants **before** users move | Users arrive already protected |
| Devices | Re-provision via Autopilot to the central tenant per wave | A device can't be "moved" between tenants |
| Waves | Pilot → 1–2 production waves, **1 week hypercare each** | Contain issues; learn from the pilot |

### Timeline (indicative)
| Phase | Weeks | Exit criteria |
|---|---|---|
| A – Discovery & design | 1–2 | Report accepted; cutover approach + pilot approved |
| D – Security baseline (opt.) | 1–3 | Baseline applied to both tenants |
| B1 – Target prep | 2–3 | Target ready; pre-staging started |
| B2 – Pilot + hypercare | 3–4 | Pilot sign-off |
| B3 – Production waves + hypercare | 4–8 | All users and laptops migrated |
| B4 – Multitenant organization | 6–8 | Cross-tenant chat/meetings/files validated |
| C – Slack → Teams (opt.) | 6–10 | Slack read-only; Teams live |
| B5 – Decommission & handover | 8–10 | Source tenants retired |

### Prerequisites
Global Admin (or agreed least privilege) in every tenant; Slack Org Owner; DNS access or a named DNS contact for each window; licensing in place (e.g. Business Premium or E3/E5 for the baseline).

---

## 4. Deployment / configuration

### B1 — Target prep
Licenses, groups, Teams/sites structure, Intune + Autopilot profiles, CA policies (report-only first), migration tool projects.

### B2/B3 — Each wave
Identical to the [tenant-to-tenant guide](https://github.com/kumarxanuj/m365-tenant-to-tenant-migration-bittitan): pre-stage → domain move (per source domain) → delta → devices via Autopilot → hypercare.

### B4 — Multitenant organization (central ↔ regional)
1. **Cross-tenant access settings** in both tenants: add the other tenant as an organization; allow inbound/outbound B2B collaboration; **trust MFA and compliant/hybrid-joined device claims**.
2. **Cross-tenant synchronization**: configure in the source of each direction; scope the users; provision as **members**, not guests.
3. **MTO**: create the multitenant organization in the owner tenant, invite the other tenant, accept, then confirm that people search works in Teams/Outlook.
4. Validate chat, presence, meetings and file sharing both ways. (Allow ~4 h for testing.)

> No mailboxes or files move between these two tenants. That is the point of MTO here.

### C — Slack → Teams
Export the workspace (plan tier dictates DM export) → migrate channels to Teams in the **regional** tenant → archive DMs in-region → set Slack read-only.

### B5 — Decommission
Remove licenses → hold period → delete source tenants; deliver handover.

---

## 5. Validation & testing
| Test | Expected |
|---|---|
| Pilot users: mail, files, Teams, laptop | Full function in the central tenant |
| Central user searches for a regional user in Teams | Found as a member; chat works without a guest switch |
| Cross-tenant meeting join | No extra MFA prompt (trust configured) |
| Regional data location | Remains in-region (admin center → Data location) |
| CA baseline | Sign-in logs show policies applied (report-only → on) |

---

## 6. Rollback
Per wave: before the domain moves, stop; after it moves, fix forward (see the T2T guide). MTO can be removed independently (leave the MTO, remove sync and cross-tenant settings) without affecting data.

---

## 7. Findings & exceptions
| # | Finding | Action |
|---|---|---|
| F1 | The partner's draft proposal had already **promised the end client an MTO** for the regional unit | Scoped it explicitly (Phase B4, ~22 h across access settings, sync and people search) rather than leaving it implied |
| F2 | The "80% Entra-joined" figure was an assumption | Made the device join-state report a Part A deliverable before committing hours |
| F3 | Discovery and execution pricing requested separately | Fixed-price A, estimated B with a ±10% change-request rule |

**Exception:** the regional tenant is intentionally **not** consolidated (data residency). This is documented as a design decision, not a gap.

---

## 8. Lessons learned
1. **Price discovery separately.** Execution estimates before discovery are guesses.
2. Read the partner's or sales draft carefully. Anything promised there becomes scope.
3. Devices are the long pole in a consolidation. Verify the join state first.
4. Apply the security baseline before users move, not after.

## 9. Handover
Discovery Report, wave reports, MTO configuration record, baseline policy export, decommission confirmation.
