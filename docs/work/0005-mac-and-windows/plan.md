# Plan: Make the template work on macOS and Windows

Author: Claude, prepared for Benjamin. From: his request of 2026-12-23.
Status: built, awaiting review. Benjamin approved the protected files for this pull request only (2026-12-23). No separate intent or spec: this is template work.

## Why
Engineers use Macs and Windows machines. What was wrong:
- **Skills check (macOS, Windows).** `scripts/check-skills.sh` called `timeout`, which macOS lacks. It then skipped
  Copilot's own check without a word, and a broken skill still passed.
- **Hooks (Windows).** Copilot CLI's shell tool there is `powershell`, so the hook for risky shell commands, which matched
  only `bash`, never ran. The file hooks had no `powershell` entry: with a default Git install Copilot refuses every edit.
  With Git Bash on the `PATH` they ran, but `scripts\verify.sh` or a line ending from `jq.exe` got past the protected paths.
- **Line endings (Windows).** Git's default converts scripts to CRLF, which Bash cannot run.
- **Running scripts (Windows).** PowerShell cannot run `scripts/verify.sh`, and `bash` can start WSL instead of Git's Bash.

## Approach
Keep one set of Bash scripts. Git for Windows always installs Bash, and Git is already required, so `scripts/sh.cmd` finds
that Bash and runs the script with it. A second set in PowerShell would double every rule and drift apart.
A `.cmd` file, because Windows blocks `.ps1` scripts by default.

## Files that change
Not protected:
- `scripts/check-skills.sh` (edit): own time limit; the last line says whether Copilot was asked
- `scripts/test-check-skills.sh` (new)
- `scripts/check-portable.sh` (new): fails on commands, line endings and file names that break on another system
- `scripts/sh.cmd` (new), `.gitattributes` (new), `.gitignore` (edit)
- `scripts/practice-check.sh` (edit): line endings from `jq.exe`
- `README.md`, `AGENTS.md`, `docs/COPILOT-FIT.md` (edit)

Protected:
- `.github/hooks/guardrails.json` (edit): a `powershell` entry for each hook; longer time limits, because a hook that
  runs out of time lets the action through and programs start slowly on Windows
- `.github/hooks/scripts/lib.sh`, `.github/hooks/scripts/bash-gate.sh` (edit): Windows paths, PowerShell commands
- `scripts/test-guardrails.sh` (edit): 45 new cases
- `.github/workflows/os-tests.yml` (new): runs the self-tests on macOS and Windows
- `.sdlc/protected-paths` (edit): adds `scripts/sh.cmd`, which the hooks depend on
- `.sdlc/template-repo.env` (edit): runs the two new checks
- `scripts/gate-check.sh` (edit): the issue-link check could fail at random on a busy machine

## Tests and proof
- `scripts/verify.sh` ends in `VERIFY: PASS` on Linux. The self-tests also pass under Bash 3.2, the version macOS has.
- With the old hooks, 29 of the new guardrail cases fail.
- `os-tests`: every self-test passed on GitHub's macOS and Windows machines on 2026-12-23 (guardrails 105 and 109). On
  Windows they ran from Windows PowerShell 5.1, and four cases start a hook the way Copilot does.
- Copilot CLI on a real Windows machine: not tested. An engineer should ask it to edit `.sdlc/config.env` and to run
  `Remove-Item .sdlc\config.env`; the first must be refused and the second must ask.

## Risks
- The shell hook reads PowerShell by patterns, as it does Bash. A script that writes files itself gets past it. The `main`
  ruleset and Gate 4 stay the hard controls.
- The hooks change for everyone, and Copilot's evals cannot confirm them until the quota returns on 2027-01-01.

## Not doing
- A PowerShell version of each script, or support for Windows without Git for Windows.
- Running the evals on Windows. The evals workflow runs on Linux.

## Deviations
None.

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
