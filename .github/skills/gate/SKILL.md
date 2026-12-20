---
name: gate
description: Prepare Gate 4 before merge. Run gate-check, review against REVIEW.md, check the diff against plan.md, write review.md and mark the pull request ready for a human reviewer.
argument-hint: "[work item folder; defaults to the current branch's item]"
disable-model-invocation: true
---
# Gate 4: ready for review?

Target: the text after the command; if empty, the folder matching the current `work/NNNN-slug` branch.

1. Run `scripts/gate-check.sh` first. It checks that intent, spec and plan were each approved by someone other
   than their author, runs `scripts/verify.sh`, compares the diff with `plan.md`, and checks that no test changed
   after a `/fix-bug` reproduction. If it ends in `GATE-CHECK: FAIL`, stop and fix that first. Treat each WARN as
   something to resolve or record under Deviations.
2. Review the branch's diff against `main` with the built-in `/review` agent, following the passes and severity
   rules in `REVIEW.md`. If the diff touches auth, input handling, secrets, customer data or dependencies, also
   run `/security-review`. If you cannot run them yourself, ask the engineer to.
3. Read `plan.md` against the diff for intent, not just file names: does the change do what the plan says, and
   nothing more?
4. Write `review.md` in the work item folder: the `gate-check.sh` output, findings by pass with severity and what
   was done about each Important one, the plan-versus-diff result, and the Gate 4 checklist from
   `docs/WORKFLOW.md`, ticked only where true.
5. Fix Important findings, or record the named reviewer's explicit acceptance of each in `review.md`.
6. Commit `review(NNNN): <title>`, push, and mark the pull request ready for review. Its description links the
   issue, intent, spec, plan and review. Copilot code review runs automatically; a human reviewer who is not the
   author must also approve (the ruleset enforces this).
7. Do not merge. Merging is the human reviewer's call.
