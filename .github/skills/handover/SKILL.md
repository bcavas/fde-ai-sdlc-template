---
name: handover
description: Load when preparing to hand a system to the customer's team - writing runbooks and operations docs, training the customer's engineers, planning ownership after the team leaves, transferring the repository, or rotating credentials at the end of an engagement.
---
# Handover

Generic practice, in our own words, drawn from *The Art of Agile Development*, *Building Microservices* and
*Enabling Microservice Success* (see Sources). The `/handover-gate` workflow uses this skill to check the handover
checklist in `docs/templates/handover-checklist.md`.

## Plan it from the start (EMS ch. 2)
- Handover is a stage you work toward from kickoff, not a meeting at the end. Name the customer's future owner in
  the charter and involve them in reviews from the first month.
- Prefer designs the customer's team can already run: their cloud, their languages, their observability tools.
  Every new technology is something they must learn before you leave (`architecture-style`).
- Track the handover checklist as part of the engagement's RAID log, with owners and dates.

## Ownership (BM ch. 10; EMS ch. 2)
- Decide who owns each service, pipeline, data store and integration after handover, by name and team. Strong
  ownership by one team works better than shared ownership by many.
- Decide who is on call, how incidents are escalated, and what support the team gives after leaving (if any), with
  an end date.

## Runbooks and operations docs (BM ch. 10; AAD ch. 15)
- For each deployable: how to deploy and roll back, how to tell it is healthy (dashboards, alerts and what each
  alert means), common failures and their fixes, how to scale it, and where its secrets live.
- Write runbooks as steps someone tired at 3 a.m. can follow, and test them: someone from the customer's team
  follows each one while the team watches.
- Keep them in `docs/runbooks/` next to the code, so they change with it.

## Training the customer's engineers (AAD ch. 15)
- Pair with them on real work, with them at the keyboard, for weeks before the end rather than one training day.
- Have them run at least one deploy, one rollback and one incident drill themselves before the handover gate.
- Walk through the ADRs that constrain future change, and the fitness functions that guard them.

## Repository transfer and access
- Engagement repositories live in your organization and are transferred to the customer's organization at
  handover. A transfer moves code, issues, pull requests and history; it does not move organization-level secrets,
  rulesets, environments, Copilot policies or the agent firewall allowlist. List each one for the customer to
  recreate, and run `scripts/apply-settings.sh` against the new owner with them.
- Remove the team's access after the transfer, and have the customer rotate every credential the team used.

## Watch for
- Knowledge that lives only in one engineer's head. If they left tomorrow, what would break?
- A runbook nobody on the customer's side has followed.
- A handover date fixed without the customer's owner agreeing they are ready.

## Sources
*The Art of Agile Development* 2nd ed. (Shore, 2021): ch. 15 (documentation, collective knowledge, onboarding
people). *Building Microservices* 2nd ed. (Newman, 2021): ch. 10 (from monitoring to observability, operating
services, ownership). *Enabling Microservice Success* (Lane, 2024): ch. 2 (team ownership and organisational
readiness).
