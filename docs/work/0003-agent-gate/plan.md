# Plan: Precise shell guardrail, and Gate 4 for the cloud agent

Author: Copilot-assisted, prepared for Benjamin. From: his request of 2026-12-23, after running the checks on his Mac.
Status: built, awaiting review. No separate intent or spec: this is template work that fixes two known defects.

## Why
- The shell hook asked about any command that named a guardrail file and contained a `>`, even `2>&1`. Commands such as
  `scripts/verify.sh 2>&1 | tail -5` only read, and the cloud agent is refused whatever asks, so it could be stopped
  from running the project's own check.
- CI ran `gate-check.sh` only on `work/*` branches. The cloud agent normally pushes to a `copilot/` branch
  ([GitHub Docs](https://docs.github.com/en/copilot/concepts/agents/cloud-agent/risks-and-mitigations)), so its pull
  requests skipped the plan, approval and `review.md` checks.

## Files that change
Several are protected. Benjamin approved the agent changing them in this one pull request.
- `.github/hooks/scripts/lib.sh`, `.github/hooks/scripts/bash-gate.sh` (edit): work out which files a command changes
  and ask only if one is a guardrail file
- `scripts/ci-gate.sh` (new): decides which pull requests need Gate 4
- `scripts/gate-check.sh` (edit): finds the work item of a branch not named `work/*`; ignores empty commits
- `scripts/test-gate-check.sh` (new): tests for both scripts
- `scripts/test-guardrails.sh` (edit): 20 new cases
- `.github/workflows/verify.yml` (edit): runs the two new scripts; re-runs when a title or base branch is edited
- `.sdlc/protected-paths` (edit): protects the two new scripts
- `docs/WORKFLOW.md`, `docs/COPILOT-FIT.md`, `README.md` (edit)

## Tests and proof
- `scripts/test-guardrails.sh`: 60 passed, 0 failed. `scripts/test-gate-check.sh`: 21 passed, 0 failed.

## Risks
- The hook now misses a change it used to catch by accident - medium x medium - redirects, `tee`, in-place `sed` and
  `perl`, `rm`, `mv`, `cp`, `ln`, `chmod`, `truncate`, `xargs`, `find`, `for` loops, `git rm`, `bash -c` and inline scripts are tested. Code owner
  review of these files is the hard control.
- The agent gives its own pull request a `chore: skip-sdlc` title - low x medium - accepted: CI shows a warning and a
  person must still approve.

## Not doing
- Requiring Gate 4 on every branch name: kickoff, lesson and template maintenance pull requests have no work item. CI
  now shows a warning on them instead of passing silently.

## Deviations
- 2026-12-23: `scripts/run-evals.sh` (edit) now prints Copilot's exit code and error output for a failed eval, and stops
  after three evals in a row where Copilot itself ended with an error. In this pull request's first evals run, the last
  seven failed within seconds of each other with nothing written, and the log did not say why.
- 2026-12-23: added at Benjamin's request, after the evals used up the Copilot monthly quota: pull requests run only the
  evals they can affect. New `scripts/select-evals.sh` and `scripts/test-select-evals.sh`; edits to
  `scripts/run-evals.sh`, `scripts/check-skills.sh`, four `evals/*/check.sh`, `evals/README.md`. `evals.yml` is
  unchanged, so its weekly and manual runs still cover the full set. Risk: a change to one skill's description can shift
  when another loads, which now shows up in the weekly run instead of on the pull request.

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
