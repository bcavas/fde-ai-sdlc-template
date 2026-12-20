---
name: working-agreements
description: Load when setting up or changing how the engagement team and the customer's team work together - roles and a RACI table, team interaction modes, code ownership, meeting cadence, decision rights, or when the teams disagree about who does what.
---
# Working agreements

Generic practice, in our own words, drawn from *Microservices: Up and Running*, *Technology Strategy Patterns*
and *The Art of Agile Development* (see Sources). The agreement lives in `docs/engagement/working-agreement.md`
(template in `docs/templates/working-agreement.md`) and is reviewed by both sides at kickoff (Gate 0).

## Roles and decision rights (TSP ch. 5)
- Write a RACI table for the decisions that matter: scope changes, architecture decisions, production releases,
  security sign-off, access to data, the handover date. One person is accountable for each; more is none.
- Name the customer's technical owner and executive sponsor, and the engagement lead. Name who approves each gate
  (`docs/WORKFLOW.md`); the author of an artifact is never its approver.

## Team interaction modes (MUR ch. 2)
- Decide how the engagement team works with each customer team, and for how long: **collaboration** (working
  closely on shared work, best during discovery and handover), **facilitating** (helping another team learn),
  or **as a service** (a clear interface, little day-to-day contact). Collaboration is expensive; use it on
  purpose and for a set period.
- Write the mode and the end date per team in the agreement, and revisit it at each stage change.

## Code ownership (AAD ch. 12)
- Within the team, own the code collectively: anyone can change anything, every change is reviewed, and nobody's
  area is off limits. This keeps knowledge spread and handover possible.
- `CODEOWNERS` is for guardrails (agent configuration, workflows, release scripts), not for splitting the
  codebase into personal territories.
- When the customer's engineers join, they get the same rights and the same review rules.

## Cadence and channels
- Agree on a weekly status update (`stakeholder-communication`), a demo cadence, where questions go, and how fast
  each side answers. Write down the escalation path for blockers.
- Agree how Copilot is used on the engagement: which surfaces, whether the cloud agent may pick up issues, and any
  customer restrictions on AI tools or models. Record restrictions in `AGENTS.md` too.

## Change it on purpose
- Review the agreement at each lifecycle stage (discovery, build, harden, handover). Change it by pull request so
  both sides see the change.

## Sources
*Microservices: Up and Running* (Mitra and Nadareishvili, 2020): ch. 2 (team topologies and interaction modes).
*Technology Strategy Patterns* (Hewitt, 2018): ch. 5 (stakeholders, RACI and decision rights). *The Art of Agile
Development* 2nd ed. (Shore, 2021): ch. 12 (collective code ownership).
