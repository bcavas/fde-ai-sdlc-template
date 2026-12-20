---
name: architecture-risk
description: Score architecture risks by impact and likelihood, run a team risk-storming session and a what-if-we-do-nothing check, and record mitigations. Use when filling a plan's Risks section or before a release or migration.
---
# Architecture risk

Generic practice from *Fundamentals of Software Architecture* and *Learning Systems Thinking*. Feeds the Risks
section of `plan.md` and the Flagged concerns of `spec.md`.

## Score it, don't feel it (FSA ch. 20)
Rate each risk on two axes, 1 (low) to 3 (high), and multiply:
- **Impact first:** how bad is it if this happens? Then **likelihood:** given the design as it is, how likely?
- 1-2 is low, 3-4 medium, 6-9 high. A high-impact risk that is unlikely because of a mitigation already in place
  scores medium, not high. Record the mitigation that earned the lower score.

## Where to look
Walk the design against the top characteristics and these usual suspects:
- **Availability:** single points of failure, one database, one region, an external API with no fallback.
- **Elasticity and scale:** what happens at 10x load, and which component saturates first (`scalability`).
- **Data integrity:** partial failures mid-write, retries that duplicate, migrations that can't be reversed
  (`distributed-resilience`, `distributed-data`).
- **Security:** each trust boundary, each secret, each place user input meets a query or a shell.
- **Unknown technology:** anything you have not run in production before scores likelihood 3 until a spike says
  otherwise.

## Team risk storming (FSA ch. 20)
Run it as a group exercise of 30 to 45 minutes, with the engineers on the engagement and, for anything touching
the customer's systems, one of the customer's engineers:
1. Each person scores the risks alone first, without discussion, against the component list or diagram. Add
   Copilot's independent pass as one more participant, scored only from `spec.md`, `plan.md` and the code.
2. Put the scores side by side. Discuss every risk where the scores differ by more than one. The disagreement is
   the finding: someone knows something the others don't.
3. For each medium or high risk, write a mitigation, its cost and an owner, or accept it on purpose with a reason
   and the name of who accepted it.
4. Risks that need the customer to act (access, data, an upstream change) go on the engagement's RAID log and the
   next stakeholder update (`stakeholder-communication`).

## Check the blind spots (LST ch. 4, 9)
- Ask "what if we do nothing?" and follow that path to its end, then do the same for the change. Sometimes the
  change carries more risk than the problem it fixes.
- Fixes can make things worse when they act on symptoms. If the same risk keeps reappearing, look for the
  structure producing it (`systems-thinking`).
- Ask how information flows and where it could be lost, changed or delayed; most data risks live there.

## Output
In `plan.md` under Risks, one line each:
`<risk> - impact x likelihood = score - mitigation (or "accepted: why") - proof the mitigation works`.
Name the riskiest step and schedule it early so it fails while it is cheap.

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 20 (risk matrix, risk assessments, risk
storming: identification, consensus, mitigation; story-level risk analysis; availability, elasticity and security
examples). *Learning Systems Thinking* (Montalion, 2024): ch. 2 (counterintuitive effects of fixes), ch. 4 (blind
spots, "what if we do nothing?"), ch. 9 (seven pattern-thinking questions).
