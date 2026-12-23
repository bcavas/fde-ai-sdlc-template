# Plan: Enforce the workflow the template describes

Author: Copilot-assisted, prepared for Benjamin. From: intent.md (2026-12-23). Status: built, awaiting review.
There is no separate spec: this is template work, and the review findings already state each fix.

## Files that change
Protected files. Tested versions are in `proposed/`; a person applies them with
`scripts/apply-proposed.sh 0002-enforcement-gaps`.
- `scripts/gate-check.sh` (edit): counts only `test(NNNN): reproduce` commits as reproductions; bug-fix lane that needs
  an issue link; folders named in the plan cover their files; requirement IDs must be in the plan; planned new files
  must exist; `--ready` requires `review.md`; ignores merges from `main`
- `scripts/verify.sh` (edit): fails on a config line the shell cannot load; works in the Bash 3.2 that macOS ships
- `.github/workflows/verify.yml` (edit): passes `--ready` when the pull request is not a draft and re-runs when it is
  marked ready; branch names reach the script through `env`, not by substitution into it
- `.github/hooks/scripts/bash-gate.sh`, `.github/hooks/scripts/lib.sh` (edit): ask before a shell command writes a
  source file, or runs `apply-proposed.sh`
- `.sdlc/config.env` (edit): `SOURCE_PATH_REGEX`, `TEST_FILE_CMD`
- `.sdlc/protected-paths` (edit): adds `scripts/apply-proposed.sh`
- `scripts/test-guardrails.sh` (edit): 16 new cases

Other files, changed directly.
- `docs/templates/` (edit): plan (requirements covered, remote calls, rollback, metrics), spec (failure paths),
  working agreement (sandbox decision)
- `.github/skills/` (edit): `fix-bug`, `gate`, `spec`, `plan-work`, `test-design`, `fitness-functions`,
  `security-design`, `security-testing`, `system-integration`, `distributed-resilience`, `delivery-metrics`
- `AGENTS.md`, `REVIEW.md`, `README.md`, `docs/WORKFLOW.md`, `docs/COPILOT-FIT.md`, `docs/engagement/README.md` (edit)
- `scripts/apply-proposed.sh` (new)
- `scripts/practice-check.sh` (new)
- `scripts/check-skills.sh` (edit): fails when the agent instructions name a missing file
- `scripts/run-evals.sh` (edit): runs an eval's `setup.sh`
- `evals/` (edit): `evals/lib/task-checks.sh`, `043`, `044`, `evals/README.md`

## Order of work
1. The check scripts, because everything else relies on their verdict.
2. The hook, the templates and the skills.
3. Eval support, the practice check and the way to change protected files.

## Tests and proof
- `scripts/test-guardrails.sh` with `proposed/` applied: 40 passed, 0 failed (24 before).
- `gate-check.sh` in scratch repositories. Passes: a feature that commits tests twice; two bugs reproduced then fixed;
  the same after merging a `main` that changed other tests; the merge commit CI checks out. Fails: a weakened test, a
  feature commit on a bug-fix branch, no issue link, a missing requirement ID, `--ready` with no `review.md`.
- `verify.sh` with `LINT_CMD=npm run lint` (no quotes) ends in `VERIFY: FAIL`; before, it ended in `VERIFY: PASS`.
- The eval runner and the checks of `043` and `044` were dry-run with a stand-in for Copilot. The evals workflow runs
  them for real on the pull request.

## Risks
- The shell-write hook refuses a harmless command in the cloud agent, where "ask" means "deny" - medium x medium - it
  looks at what a command writes, not at every path it mentions; eight look-alikes are tested; an empty
  `SOURCE_PATH_REGEX` turns it off.
- The playbook advises against approval prompts during the build, because they stall parallel sessions - low x medium -
  accepted: the message sends the agent to the edit tool, so a prompt should be rare.
- `fix-bug` can now load by itself and could take over a task that only needs `debugging-method` - low x low - eval
  `005` still covers `debugging-method`.
- Not run under Bash 3.2 itself: no copy was available. Newer Bash features were avoided.

## Not doing
- Checking for a quoted approval in each `Decision:` line: `Approved by:` with a name other than the author's covers it.
- Failing on a stale `review.md`: it warns. The ruleset already drops approvals when new commits are pushed.

## Follow-ups
- `gate-check.sh` runs only on branches named `work/*`. Any other name skips it, leaving `verify`, Copilot review and a
  human approval. Decide whether other names should need a `chore: skip-sdlc` title.
- Pin workflow actions to commit SHAs (already listed in work item 0001).

## Deviations
- 2026-12-23: replaced the check of eval `042`, which failed in the pull request's first evals run although `secure-coding`
  loaded. Its patterns read one line at a time, so they rejected a safe `execute()` call written over several lines and
  accepted an f-string query written over several lines. `query_check.py` parses the file instead.
- 2026-12-23: pull request 2 was merged before the protected files were applied. With Benjamin's one-time approval the
  agent applied them, unchanged from `proposed/`, in a follow-up pull request that Benjamin reviews.

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Every requirement has a step, and every acceptance check has a proof
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
