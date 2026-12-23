# Plan: <title>

Author: <name>. From: spec.md (<date>). Status: draft | approved | in progress | done.

## Files that change
<One line per file, or a folder ending in `/`. `scripts/gate-check.sh` compares this list with the diff.>
- <path> (new | edit | delete, step <n>): <why>

## Order of work
1. <step>
2. <step>

## Requirements covered
<One row per requirement ID in `spec.md`; `scripts/gate-check.sh` fails if one is missing here. Split a requirement that
says "and" or "or" (R1a, R1b) in the spec, so each half gets its own step.>
| Requirement | Step | Proof |
|---|---|---|
| R1 | <n> | <test file or command> |

## Remote calls
<One row per call that leaves the process, including calls hidden inside an SDK, or "none".>
| Call | Timeout | Retry | What the user sees when it fails | Test |
|---|---|---|---|---|

## Tests and proof
- <test file or command> proves <acceptance check A#>

## Risks
- <what could break> - impact x likelihood = score - <mitigation, or "accepted: why">

## Rollback
<If this deploys: the one command that undoes it, and when it was last rehearsed. Otherwise "not deployed".>

## Not doing
<Options considered and rejected while planning.>

## Deviations
<Filled in during build. Each entry: date, what changed from the plan, why.>

## Metrics
<Filled in by `/gate`. Used in the retro (`delivery-metrics`), never to compare people.>
- First run of `scripts/verify.sh` after the build passed: <yes / no>
- Important findings in review: <count>. Deviations: <count>. Fix commits after review: <count>
- Plan approved: <date>. Merged: <date>

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Every requirement has a step, and every acceptance check has a proof
- [ ] Every remote call has a timeout and a tested failure
- [ ] If it deploys, rollback is one command with a rehearsal date
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
