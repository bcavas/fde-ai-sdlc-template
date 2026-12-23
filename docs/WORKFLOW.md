# Workflow: the forward deployed engineering loop

An engagement moves through five stages. Inside the build stage, every piece of work runs the same loop:
intent, spec, plan, build, review. Each stage ends by committing one artifact, and the next stage starts by
reading it. Every gate is decided by someone other than the author of what it approves.

## Engagement stages

```
kickoff ──► discovery ──► build (the loop, repeated) ──► harden ──► handover ──► retro
 Gate 0        │                                          │            │
            customer-                               security-design  handover   productize-learnings
            discovery                               release-safety   skill +    delivery-metrics
                                                    observability    /handover-gate
                                                    + Gate 5 per release
```

| Stage | What happens | Skills and commands | Ends when |
|---|---|---|---|
| Kickoff | Charter, working agreement, repository settings | `/kickoff`, `working-agreements` | Gate 0: engagement lead and customer technical owner agree |
| Discovery | Interviews, glossary, event storming, first intents | `customer-discovery`, `domain-modeling`, `/intent` | The first work items pass Gate 1 |
| Build | The loop below, repeated per work item | `/intent` `/spec` `/plan-work` `/fix-bug` `/gate` | Scope for the release is merged |
| Harden | Security, release safety and operability for production | `security-design`, `security-experiments`, `release-safety`, `observability`, `/release-gate` | Gate 5 passes for the release |
| Handover | Runbooks, training, ownership, repository transfer | `handover`, `/handover-gate` | The handover gate passes |
| Retro | What to reuse, how delivery went | `productize-learnings`, `delivery-metrics`, `/lesson` | Learnings are filed with the product team and this template |

## The loop for one work item

```
idea / bug / customer request
      │
  /intent    ──► intent.md + GitHub issue   Gate 1: engagement lead + customer stakeholder
      │
  /spec      ──► spec.md (+ ADRs)           Gate 2: a second engineer
      │
  /plan-work ──► plan.md                    Gate 3: a second engineer
      │
  build      ──► code + tests               by an engineer with Copilot, or the Copilot cloud agent on the issue
      │
  /gate      ──► review.md + ready PR       Gate 4: Copilot code review + a human approval (ruleset)
      │
  merge to main
      │
  /release-gate ──► security handoff        Gate 5: security team decides (outside GitHub),
      │                                     release approver records it and approves `production`
  release workflow deploys
      │
  /lesson    ──► docs/lessons.md, AGENTS.md   when something went wrong
```

### Where am I?

Look in `docs/work/NNNN-slug/` on the work item's branch. The first row that matches is where the item is.

| What you see | Phase | Next |
|---|---|---|
| Pull request merged | Done | `/release-gate` when a release is due |
| `review.md`, and the pull request is ready | Gate 4 | A human reviewer approves and merges |
| `plan.md` approved, or a `test(NNNN): reproduce` commit | Build | Finish the steps, then `/gate` |
| `plan.md` not yet approved | Gate 3 | A second engineer decides |
| `spec.md` approved | Plan | `/plan-work` |
| `spec.md` not yet approved | Gate 2 | A second engineer decides |
| `intent.md` approved | Design | `/spec` |
| `intent.md` not yet approved | Gate 1 | Engagement lead and customer stakeholder decide |
| No folder | Capture | `/intent`, or `/fix-bug` for a small bug |

Start a fresh session at each phase: the committed files carry everything the next one needs.

A small bug fix (`/fix-bug`) needs no intent, spec or plan, only an issue and a failing test committed before the fix.
`scripts/gate-check.sh` recognises such a branch by its commits. It still needs Gate 4.

Small changes (typo, one-line config) can skip straight to build with a pull request titled
`chore: skip-sdlc <reason>`. They still need Gate 4.

## Gates

Each artifact has a `## Gate` section with a `Decision:` line and an `Approved by:` line. The approver fills them,
never the author, and commits on the work item branch. `scripts/gate-check.sh` refuses an artifact approved by its
own author.

**Gate 0, kickoff.** Does the customer's technical owner agree with the problem, scope, dates and working
agreement? Approvers: engagement lead and customer technical owner.

**Gate 1, intent.** Is the problem real and stated in one paragraph? Is "out of scope" filled in? Is it worth a
spec? Approvers: engagement lead and a customer stakeholder.

**Gate 2, spec.** Does every open question have an answer or a carried-forward note? Is every flagged concern
resolved or accepted on purpose? Does every failure path have an acceptance check? Are the customer's compliance
rules respected? Approver: a second engineer.

**Gate 3, plan.** Does it list the files that change, the order, the risks and the proof? Could another engineer,
or the Copilot cloud agent assigned to the issue, implement from it alone? Does every requirement have a
step, and every remote call a timeout? If it deploys, is rollback one command that has been rehearsed? Approver: a
second engineer.

**Gate 4, merge.** `scripts/gate-check.sh` passes (the verify workflow runs it on pull requests from
`work/*` branches and from the cloud agent, and fails one that is ready for review without a `review.md`). Copilot
code review has run and every Important finding is fixed or accepted by name in `review.md`. The diff matches
`plan.md`. No test changed after a bug was reproduced. Enforced by the `main` ruleset: one approval from someone
other than the last pusher, code owner review for guardrail files, `verify` and `secret-scan` passing.

**Gate 5, production release.** The enterprise security team reviews and approves outside GitHub. `/release-gate`
prepares `docs/releases/<version>/security-handoff.md` for them. When they approve, the release approver records
the approval reference, reviewer and date in that file through a reviewed pull request. The release workflow
checks the file (`scripts/release-check.sh`) before and after the `production` environment's approval, and the
approver may not approve a deploy they started.

**Handover gate.** Every item in `docs/engagement/handover.md` has evidence. Approvers: engagement lead and the
customer's technical owner.

## Working with Copilot

| Surface | Use it for | Guardrails that apply |
|---|---|---|
| Copilot CLI | Interactive work on a work item branch; running the workflow skills | `.github/hooks` (ask before risky commands), local sandbox if turned on, skills, agents, `AGENTS.md` |
| VS Code agent mode | The same, inside the editor | Skills and instructions; hooks are in preview there, so rely on rulesets |
| Copilot cloud agent | Implementing an issue whose plan passed Gate 3 | `.github/hooks` (risky commands refused), firewall, `copilot-setup-steps.yml`, rulesets |
| Copilot code review | Every pull request, automatically | `REVIEW.md`, `AGENTS.md`, `.github/copilot-instructions.md` |

Each session that writes files gets its own git worktree (`git worktree add ../<repo>-NNNN work/NNNN-slug`), so parallel
sessions can't commit each other's unfinished work. Read-only helpers may share one.

Assign an issue to the cloud agent only after its plan is approved. Choose the `work/NNNN-slug` branch as its base
branch, so it starts with the approved plan, and tell it which work item folder to follow. The agent works on a branch
of its own, usually `copilot/...`:
- Into the `work/NNNN-slug` branch, its pull request is reviewed there. Gate 4 runs when that branch goes to `main`.
- Into `main`, it passes the same Gate 4 checks as a `work/*` branch. `gate-check.sh` finds the work item from the
  `docs/work/NNNN-slug/` folder the pull request changes. The engineer runs `/gate` on the agent's branch.
- A small change needs no plan if its title is `chore: skip-sdlc <reason>`. CI then warns the approver to judge it.

GitHub doesn't run workflows on the agent's pushes until someone clicks **Approve and run workflows**. The engineer who
assigned the issue is the pull request's author for review purposes.

## Skills

Engineering practice is packaged as skills in `.github/skills/` that Copilot loads when a task matches. Each cites
the books it is distilled from, in our own words. `AGENTS.md` lists which skill fits which task.

| Group | Skills |
|---|---|
| Coding | `code-craft`, `code-design`, `error-handling`, `test-design`, `debugging-method`, `refactoring`, `performance-tuning`, `concurrency` |
| Architecture | `architecture-characteristics`, `architecture-style`, `component-boundaries`, `architecture-decisions`, `fitness-functions`, `architecture-risk`, `distributed-resilience`, `scalability`, `distributed-data`, `systems-thinking` |
| Design and delivery | `api-design`, `domain-modeling`, `observability`, `security-design`, `release-safety`, `incremental-migration`, `event-design`, `distributed-workflows` |
| Secure coding | `secure-coding`, `security-assumptions`, `dependency-safety`, `security-testing`, `pipeline-security`, `security-experiments` |
| Engagement | `customer-discovery`, `system-integration`, `deployment-models`, `stakeholder-communication`, `handover`, `productize-learnings`, `working-agreements`, `delivery-metrics` |
| Workflow (typed as commands; Copilot also loads `fix-bug` itself) | `/kickoff`, `/intent`, `/spec`, `/plan-work`, `/fix-bug`, `/gate`, `/release-gate`, `/handover-gate`, `/lesson` |

Skills are advisory. Where a rule must hold every time, back it with a check that `scripts/verify.sh` runs (a lint
rule or a fitness function under `tests/architecture/`).

**Changing a skill** is a policy change for every engagement:
1. Edit it on a work branch, keeping the source citation accurate. Engagement-specific rules go in `AGENTS.md`.
2. Run `scripts/check-skills.sh` (structure, names, links, and Copilot's own load check if the CLI is installed).
3. Run its trigger eval (`scripts/run-evals.sh 027`), or let the evals workflow run it on the pull request.
4. The engagement lead reviews it (CODEOWNERS).

**Changing a protected file** (`.sdlc/protected-paths`) stays a person's step:
1. The agent puts a tested version in `docs/work/<item>/proposed/<same path>` and says what it changes and why.
2. A person runs `scripts/apply-proposed.sh <item>` on the branch. It shows each diff, asks, copies the file and runs
   `scripts/test-guardrails.sh`.
3. They delete the `proposed/` folder, commit, and the pull request goes through Gate 4 with code owner review.

## Decisions

An architecturally significant choice gets an ADR in `docs/adr/` (template in `docs/templates/adr.md`), with a
decision owner and a reviewer who is not the author. If it binds the customer after handover, their technical
owner reviews it too. Each ADR's Compliance section names the check that keeps it.

## Branches and commits

- One branch per work item: `work/NNNN-slug`; one per release: `release/<version>`.
- Commit `intent.md`, `spec.md` and `plan.md` as they pass, so the history shows when each gate passed:
  `intent(NNNN): ...`, `spec(NNNN): ...`, `plan(NNNN): ...`, `test(NNNN): ...`, `fix(NNNN): ...`, `review(NNNN): ...`.
- When the build departs from the plan, update `plan.md` in the same commit.

## AI credits

Copilot usage is metered in AI credits. Set a budget per engagement with the organization admin, and watch the
evals workflow and code review on every push, which are the steady consumers. Pull requests run only the evals they can
affect; the full set runs weekly.
