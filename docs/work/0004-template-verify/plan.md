# Plan: Give the template its own test commands

Author: Copilot-assisted, prepared for Benjamin. From: his request of 2026-12-23.
Status: built, awaiting review. No separate intent or spec: this is template work that fixes one known defect.

## Why
`scripts/gate-check.sh` always failed in the template's own repository. `scripts/verify.sh` had no commands to run,
because `.sdlc/config.env` is empty on purpose: every project made from the template copies it. A gate that always fails
teaches people to ignore it.

## Files that change
Several are protected. Benjamin approved the agent changing them in this one pull request.
- `.sdlc/template-repo.env` (new): the self-tests and lint checks, as commands
- `scripts/verify.sh` (edit): reads that file only when `origin` is the repository it names
- `scripts/test-gate-check.sh` (edit): 16 new cases
- `.sdlc/protected-paths` (edit): protects the new file
- `README.md` (edit)

## Tests and proof
- In this repository `scripts/verify.sh` ends in `VERIFY: PASS (2 step(s))`.
- `scripts/test-gate-check.sh`: 37 passed, 0 failed. The cases for the template itself failed before the fix.

## Risks
- A new project passes on the template's tests instead of its own - low x high - the match is on the exact owner and
  name; similar names, no `origin` and a missing name are tested and stay NOT CONFIGURED.

## Not doing
- A clone with no `origin`, or a copy of the template under another name, gets NOT CONFIGURED until `TEMPLATE_REPO` is set.
- `verify.yml` keeps its separate self-test steps, because projects need them. In this repository they run twice.

## Deviations
None.

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
