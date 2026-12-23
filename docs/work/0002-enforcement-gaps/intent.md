# Intent: Enforce the workflow the template describes

Author: Copilot-assisted, prepared for Benjamin. Date: 2026-12-23. Status: draft.
Source: review finding (retrospective of the first project built with this workflow)
Issue: none yet

## Problem
The first project built with this workflow followed Plan, Design and Build well, then skipped the review gate on all
four pull requests, and most file edits went around the hooks. The rules were written down but few were enforced, and
some check scripts gave wrong answers. Most of the same gaps exist here. Two are worse, because `gate-check.sh` runs
in the required `verify` check: a feature branch that adds tests twice, and any small `/fix-bug` branch, cannot merge.

## Proposed outcome
The required check is right in both directions: correct work passes, and a broken configuration, a missing review or an
unplanned requirement fails. The templates ask for what was forgotten (failure paths, timeouts, rollback).

## Affected users and systems
Engineers on engagements using this template, the Copilot cloud agent, the verify workflow.

## Constraints
- The template stays standalone (`scripts/check-standalone.sh`).
- An agent does not change files in `.sdlc/protected-paths`; a person applies them.
- The reference is the AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook).

## Out of scope
- Separation of duties and the human approval on every pull request: the `main` ruleset already covers them.
- Branches not named `work/*`, which skip `gate-check.sh` by design (see the plan's follow-ups).

## Success looks like
- `scripts/test-guardrails.sh` passes with the new cases, and each defect no longer reproduces.
- Evals `043` and `044` pass in the evals workflow.

## Open questions
- none

## Gate
- [ ] Problem is real and stated plainly
- [ ] Out of scope is filled in
- [ ] Worth a spec
Decision: <accept / reject / park>, <date>, <one-line reason>
Approved by: <engagement lead>, <customer stakeholder> (neither may be the author)
