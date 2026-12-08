# Multitenant organization (MTO): step by step

Use this when one tenant **must stay separate** (data residency, a regulated entity) but users need to find and work with each other like one company.

## Prerequisites
- Microsoft Entra ID P1 in every tenant taking part (cross-tenant sync).
- Global Administrator in each tenant, at least for setup.
- A decision on **which tenant owns** the MTO (normally the central/target tenant).
- Agreed scope: which users/groups from each tenant are synced to the other.

## 1. Create the MTO (owner tenant)
1. **Microsoft 365 admin center → Settings → Org settings → Organization profile → Multitenant collaboration**.
2. **Create multitenant organization** → name it → **Add tenants**: enter the regional tenant's **tenant ID** and a friendly name.
3. Choose **sync users**. The wizard creates the cross-tenant access settings and an outbound sync configuration in the owner tenant.
4. Choose the **users or groups to share** (use one security group, e.g. `MTO-Share-Central`, so scope is easy to change later).

## 2. Join (regional tenant)
1. Same page in the regional tenant → **Join an existing multitenant organization**.
2. Enter the **owner tenant ID** → join.
3. Configure the reverse direction: share `MTO-Share-Regional` with the owner tenant.
4. Wait. Joining and first sync can take up to a few hours.

## 3. Check cross-tenant access settings (both tenants)
**Entra admin center → External Identities → Cross-tenant access settings → Organizational settings → <partner>**
- **Inbound → Cross-tenant sync:** *Allow users sync into this tenant* = ✔
- **Inbound → Trust settings:** *Automatically redeem invitations* = ✔ (no consent prompt)
- **Outbound → Trust settings:** *Automatically redeem invitations* = ✔
- Optional: trust partner MFA and compliant-device claims, if the CA policies in both tenants are aligned.

## 4. Check the sync configuration (source side)
**Entra → Cross-tenant synchronization → Configurations → <config>**
- **Provisioning → Mappings:** `userType` = **Member** (MTO default). Members show in the GAL, Teams search and people cards.
- **Users and groups:** only the share group is assigned.
- **Provision on demand** with one test user → check the target: user is created as **Member**, with `#EXT#` in the UPN.
- **Provisioning logs:** zero failures before scaling up.

## 5. What users get
| Feature | Works? | Note |
|---|---|---|
| Teams search, chat, calls | Yes | New Teams client; people appear as members of the other org |
| Shared channels / team membership | Yes | Owner adds them like internal users |
| GAL / Outlook address book | With extra step | Needs mail-enabled objects: use the Exchange GAL sync option or mail contacts |
| Viva Engage (Yammer) | Separate setup | Optional |
| Sign-in | Own tenant | Users keep their own accounts and passwords |

## 6. Rollback
- Remove the partner tenant from the MTO (owner) or **Leave** (member) in the admin center.
- Then stop and delete the sync configuration; synced B2B accounts stay until you delete them (soft-deleted for 30 days).

## Common pitfalls (from documentation)
- Sync is one-way per configuration. You need a configuration in **each** tenant for a two-way experience.
- An existing B2B **guest** for the same person conflicts with the synced member. Clean up guests or set matching.
- New Teams client is required for the MTO experience; classic Teams shows them as guests.
