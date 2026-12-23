# AI-native SDLC template for forward deployed engineering teams

A starting point for each customer engagement, for teams on GitHub Copilot Enterprise. It takes a team from
discovery to a production system the customer can run without them, with the same intent, spec, plan, build and
review loop on every piece of work, approved by two people at every gate and enforced by GitHub rather than by
anyone's memory. See [docs/COPILOT-FIT.md](docs/COPILOT-FIT.md) for what runs where and why, and
[docs/WORKFLOW.md](docs/WORKFLOW.md) for the stages and gates.

## Start an engagement

1. Click **Use this template** → **Create a new repository**, private, in your organization. Engagement
   repositories live in your organization and are transferred to the customer at handover.
2. Each engineer sets up their machine (see [Set up your machine](#set-up-your-machine)) and signs in to Copilot CLI
   with an Enterprise seat.
3. By hand (these files are protected from agent edits): fill in `.sdlc/config.env` with the build, test, lint and
   format commands and `RELEASE_APPROVERS`; replace `@ENGAGEMENT-LEAD` in `.github/CODEOWNERS`.
   Quote globs so the shell doesn't expand them early, e.g. `TEST_CMD="node --test 'tests/**/*.test.js'"`.
4. Run `scripts/apply-settings.sh <owner/repo>` to see the settings it will apply, then again with `--apply`.
   It sets the `main` ruleset, the `production` environment and any security add-ons your organization has, and
   lists the Copilot policies an organization admin must set by hand.
   Put a format check in `LINT_CMD` too, and your source folders in `SOURCE_PATH_REGEX`.
5. Run `scripts/test-guardrails.sh` and `scripts/test-gate-check.sh` (0 failed) and `scripts/verify.sh` (ends in `VERIFY: PASS` once configured).
6. In Copilot CLI, run `/kickoff <customer and engagement>` to write the charter and working agreement (Gate 0).
7. Add your stack's setup to `.github/workflows/copilot-setup-steps.yml` and `verify.yml`, and the real deploy step
   to `release.yml`.
8. Replace this README with the engagement's own.

## Set up your machine

The template works the same on macOS, Windows and Linux. It needs Git, Bash, `jq`, the GitHub CLI and Copilot CLI.

| | Install | Run a script |
|---|---|---|
| macOS ([Homebrew](https://brew.sh)) | `brew install git jq gh` and `brew install --cask copilot-cli` | `scripts/verify.sh` |
| Windows (PowerShell) | `winget install Git.Git jqlang.jq GitHub.cli GitHub.Copilot`, then open a new terminal | `scripts\sh.cmd scripts/verify.sh` |
| Linux, or Windows with WSL | `git`, `jq` and `gh` from your package manager, and `npm install -g @github/copilot` | `scripts/verify.sh` |

On Windows, put `scripts\sh.cmd` in front of every script this template names. It runs the script with the Bash that
Git for Windows installs, so nobody needs to leave PowerShell. Don't type `bash scripts/verify.sh` there: `bash` can
start WSL, which is a separate Linux machine without your tools. With WSL, install everything inside it and keep the
repository there too.

Check the setup with `scripts/test-guardrails.sh`: it must end with `0 failed`. A repository cloned before
`.gitattributes` existed can have Windows line endings in it; clone it again.

## Day-to-day loop

| Step | You type | Artifact | Gate (approved by someone other than the author) |
|---|---|---|---|
| Capture | `/intent <idea or bug>` | `docs/work/NNNN-slug/intent.md` + issue | 1: engagement lead + customer stakeholder |
| Design | `/spec` | `spec.md`, ADRs | 2: second engineer |
| Plan | `/plan-work` | `plan.md` | 3: second engineer |
| Build | you with Copilot, or assign the issue to the cloud agent | code + tests | |
| Bug fix | `/fix-bug <bug>` | failing test, then fix | |
| Review | `/gate` | `review.md` + ready pull request | 4: Copilot code review + a human approval |
| Release | `/release-gate <version>` | `docs/releases/<version>/security-handoff.md` | 5: security team (outside GitHub), recorded by the release approver |
| Leave | `/handover-gate <date>` | `docs/engagement/handover.md` | handover: engagement lead + customer owner |
| Learn | `/lesson <what went wrong>` | `docs/lessons.md`, `AGENTS.md` | |

## What's in the box

```
AGENTS.md                         agent instructions (fill in per engagement)
REVIEW.md                         review passes and severity rules (read by Copilot code review)
.github/copilot-instructions.md   the key rules, for surfaces that read only this file
.github/instructions/             path-specific rules (tests)
.github/skills/                   40 practice skills + 9 workflow commands
.github/agents/                   planner, reviewer, verifier, researcher
.github/hooks/                    guardrail hooks for Copilot CLI and the cloud agent
.github/workflows/                verify (required check), os-tests (macOS and Windows), evals, release (Gate 5),
                                  copilot-setup-steps, copilot-code-review
.github/CODEOWNERS                engagement lead reviews agent configuration and guardrails
.github/ISSUE_TEMPLATE/           work item issue form
docs/WORKFLOW.md                  stages, the loop and the gates
docs/COPILOT-FIT.md               how the template maps onto Copilot Enterprise and GitHub
docs/templates/                   intent, spec, plan, ADR, incident, charter, working agreement,
                                  security handoff, security experiment, handover checklist
docs/engagement/ docs/releases/ docs/runbooks/ docs/adr/ docs/work/ docs/lessons.md
.gitattributes                    the same line endings on every operating system
.sdlc/config.env                  your stack's commands, guardrail patterns, release approvers
.sdlc/template-repo.env           checks for the template's own repository; ignored in, and safe to delete from, a project
.sdlc/protected-paths             files Copilot's file tools may not edit
.sdlc/forbidden-references        references check-standalone.sh refuses
scripts/verify.sh                 the single "done" check
scripts/sh.cmd                    runs any of these scripts on Windows, from PowerShell or cmd
scripts/gate-check.sh             deterministic Gate 4 checks
scripts/ci-gate.sh                decides which pull requests need them (run by the verify workflow)
scripts/test-gate-check.sh        self-test for both, on throwaway repositories (no AI credits)
scripts/release-check.sh          Gate 5 check of the security handoff
scripts/apply-settings.sh         rulesets, environment, security add-ons; admin checklist
scripts/test-guardrails.sh        self-test for the hooks (no AI credits)
scripts/check-skills.sh           skill lint, including Copilot's own load check
scripts/test-check-skills.sh      self-test for the skill lint (no AI credits)
scripts/check-portable.sh         fails on commands, line endings or file names that break on macOS or Windows
scripts/check-standalone.sh       fails if the repo depends on anything outside itself
scripts/apply-proposed.sh         a person applies an agent's proposed change to a protected file
scripts/practice-check.sh         compares merged pull requests with the workflow (for the retro)
scripts/select-evals.sh           picks the evals a pull request can affect
scripts/test-select-evals.sh      self-test for that choice (no AI credits)
scripts/run-evals.sh              agent regression evals with Copilot CLI
evals/                            44 eval cases
```

## Guardrails

| Layer | Where | Effect |
|---|---|---|
| `protect-paths.sh` hook | Copilot edits a file | Denies edits to anything in `.sdlc/protected-paths` |
| `block-secrets.sh` hook | Copilot writes content | Denies likely API keys, tokens and private keys |
| `guard-tests.sh` hook | Copilot edits a test while `.sdlc/fix-mode` exists | Denies it, so a fix can't weaken its test |
| `bash-gate.sh` hook | Copilot runs a shell command | Asks (CLI) or refuses (cloud agent) pushes to `main`, force pushes, production deploys and shell writes to guardrail or source files |
| `main` ruleset | Every merge | Pull request with a human approval not from the last pusher, code owners, `verify` and `secret-scan` green |
| `production` environment | Every deploy | Release approver must approve; self-review blocked; `release-check.sh` must pass |
| Copilot cloud agent validation | Agent pull requests | CodeQL, dependency check and secret scanning, no security licence needed |
| CI secret scan | Every pull request | gitleaks, so secret scanning doesn't depend on a GitHub add-on |

Hooks are a strong default, not a sandbox: a determined shell command can get around pattern checks, and hooks
fail open on timeout. The rulesets and the environment are the hard controls. The hooks need `jq`; without it they
deny every file edit.

On an engineer's machine the real limit is Copilot CLI's local sandbox, which is off until someone runs
`/sandbox enable`. Decide with the team whether to require it, and record that in the working agreement
([docs/COPILOT-FIT.md](docs/COPILOT-FIT.md)).

## AI credits

Copilot CLI, the cloud agent, code review and the evals workflow use AI credits. Agree a budget per engagement
with your organization admin.
