# Spec: <title>

Author: <name>. From: intent.md (<date>). Status: draft | accepted.
Skills applied: <list the skills that shaped this spec, with versions or commit if relevant>

## Summary
<One paragraph: what will exist when this is done.>

## Requirements
### Functional
- R1: <requirement>  (traces to: intent "Proposed outcome")
### Non-functional
- N1: <characteristic> - <measurable target> - <scope> - proof: <test, fitness function or observation>  (mark the top three)

## Design
<Approach, data model changes, interfaces, UI notes. Diagrams or mock links welcome.>
Decisions: <links to docs/adr/NNNN-*.md for architecturally significant choices, or "none">

## Security assumptions
<Fill when the work touches a critical function or adds an entry point (`security-assumptions`); otherwise "none".>
- Critical functions supported: <which, or none>. Can be switched off in an incident: <components, or none>.
- Assumptions: <what must stay true> - covered by: <test / guard / experiment later / accepted because ...>
- Attacker decision tree: <goal, then the cheapest paths first, each with its mitigation or "none">

## Failure paths
<One row per remote call and per saved change: what if it fails, hangs, or happens twice? What if the recovery fails
too? "none" only if the work has neither.>
| Call or saved change | What goes wrong | What the user sees | If the recovery fails too | Check |
|---|---|---|---|---|
| | | | | A<n> |

## Alternatives considered
- <option>: <why not>

## Answers to intent open questions
- <question>: <answer or "carried forward: why">

## Flagged concerns
<Anything that conflicts with a constraint, a skill, or common sense. Each needs a resolution before Gate 2.>
- C1: <concern>. Resolution: <resolved how / accepted because>

## Acceptance checks
- A1: <checkable statement, e.g. "test_x passes", "endpoint returns 200 with field y">

## Gate
- [ ] Every open question answered or carried forward
- [ ] Every flagged concern resolved or accepted on purpose
- [ ] Every failure path has an acceptance check
- [ ] Acceptance checks are checkable without asking anyone
- [ ] The customer's compliance and data rules are respected or flagged
Decision: <accept / revise>, <date>
Approved by: <second engineer, not the author>
