---
name: plan-work
description: From an accepted spec.md, produce an implementation plan.md that a second engineer reviews before any code is written.
argument-hint: "[work item folder; defaults to the current branch's item]"
disable-model-invocation: true
---
# Plan the implementation

Named `plan-work` so it does not collide with Copilot's own plan mode.
Target: the text after the command; if empty, the folder matching the current `work/NNNN-slug` branch.

1. Read `intent.md` and `spec.md`. If the spec's Decision is not "accept" with an "Approved by" name that differs
   from the author, stop and say so.
2. Read the code that will change. Draft a plan from `docs/templates/plan.md`: files that change, order of work,
   the test or check that proves each acceptance check, risks. For each assumption in the spec's "Security
   assumptions" section marked as covered by a test or guard, name that test or guard (`security-testing`).
   Fill "Requirements covered" with a row for every requirement ID, "Remote calls" with a row for every call that
   leaves the process (`distributed-resilience`), and "Rollback" if the change deploys (`release-safety`).
   Apply `code-design` to any new or reshaped module, class or interface, and `test-design` to choose the proofs.
3. Before presenting, challenge the plan and include the answers: what could this break, which step is riskiest,
   and which alternatives were rejected and why. Score the risks with `architecture-risk`; for a change that
   touches the customer's systems, recommend a team risk-storming session. For each architecture rule the spec
   or an ADR relies on, plan a fitness function (`fitness-functions`) as one of the proofs.
4. Iterate with the engineer until someone else could implement from the plan alone (another engineer or the
   Copilot cloud agent assigned to the issue).
5. Write `plan.md`, commit `plan(NNNN): <title>` and push. Gate 3 is decided by a second engineer. Do not change
   code until the plan's Decision line says approved with an "Approved by" name that differs from the author.
6. Once approved, implement following the plan and the coding skills (`code-craft`, `error-handling` and others as
   they apply). Run `scripts/verify.sh` as you go. Record any departure under "Deviations" in the same commit.
7. When the plan is complete, use the `verifier` agent, then suggest `/gate`.
