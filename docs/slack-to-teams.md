# Slack → Teams

## Decide what moves
| Slack | Teams | Notes |
|---|---|---|
| Public channels | Standard channels in a team per department | Archive dead channels instead of moving them |
| Private channels | Private channels | Members must exist in the target first |
| DMs / group DMs | Usually **not** migrated | Export depends on the Slack plan; tell users early |
| Files | Channel's SharePoint folder | Biggest part of the data |
| Apps / workflows | Rebuild (Power Automate, Teams apps) | List them in discovery |

## Export options
- Slack **workspace export** (public channels on any plan; more with Business+/Enterprise and approval).
- A migration tool (third-party Slack→Teams tool) when history must be kept in the channel itself.
- Minimum viable option: export, archive the export to SharePoint, start fresh in Teams.

## Steps
1. Channel inventory → map each to team/channel (spreadsheet).
2. Create the teams and channels in the target, with owners.
3. Migrate files first, then messages if you're using a tool.
4. Set the Slack workspace to read-only on the cutover date; keep it for the agreed period, then close it.
