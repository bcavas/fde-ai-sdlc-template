# Handover checklist: <customer> - <engagement name>

Target handover date: <YYYY-MM-DD>. Customer owner: <name>. Updated by `/handover-gate`.

## Still open
| Item | Owner | Due |
|---|---|---|

## Ownership
- [ ] Every service, pipeline, data store and integration has a named owner on the customer's side: <path>
- [ ] On-call and escalation agreed: <path>
- [ ] Post-handover support from our team, if any, has an end date: <date>

## Operations
- [ ] A runbook per deployable in `docs/runbooks/` (deploy, rollback, health, alerts, common failures): <paths>
- [ ] Someone from the customer's team has followed each runbook while we watched: <dates>
- [ ] Dashboards and alerts live in the customer's tools: <links>

## Knowledge
- [ ] The customer's engineers ran a deploy, a rollback and an incident drill themselves: <dates>
- [ ] ADRs that constrain future change walked through with them: <list>
- [ ] Glossary and domain notes are current: `docs/engagement/glossary.md`

## Repository transfer
- [ ] Customer organization: <name>. Person who accepts the transfer: <name>
- [ ] Settings to recreate on their side (not moved by a transfer): rulesets, environments and their reviewers,
      Actions and Agents secrets, Copilot policies, cloud agent firewall allowlist, code review settings
- [ ] `scripts/apply-settings.sh` run against the new owner with them
- [ ] Our team's access removed after the transfer
- [ ] Every credential the team used has been rotated by the customer: <list>

## Gate
Decision: <passed>, <date>
Approved by: <engagement lead>, <customer technical owner>
