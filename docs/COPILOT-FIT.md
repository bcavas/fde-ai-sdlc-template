# How this template fits Copilot Enterprise and GitHub

Checked 2026-12-20 (local sandbox row: 2026-12-23). Copilot changes quickly; recheck a row before relying on it, and
update this file in the same pull request as the change it describes.

## Decisions this template is built on

| Decision | Why |
|---|---|
| Engagement repositories live in your organization and are transferred to the customer at handover | Every control the template relies on (cloud agent access, firewall, secrets, rulesets, code review billing) belongs to the organization that owns the repository, so you control them from day one. It still works in a customer's organization if their admins apply the same settings. |
| No dependency on GitHub security add-ons | Which add-ons the enterprise has is unknown. The cloud agent's validation (CodeQL, dependency check, secret scanning) needs no licence ([changelog](https://github.blog/changelog/2026-03-18-configure-copilot-coding-agents-validation-tools)); CI runs gitleaks; `apply-settings.sh` turns on push protection or code scanning where the licence exists ([About GitHub Advanced Security](https://docs.github.com/en/get-started/learning-about-github/about-github-advanced-security)). |
| Gate 5 is the enterprise security team's review, done outside GitHub | The release approver records the team's approval reference in the security handoff file; the `production` environment's required reviewer and `release-check.sh` enforce it ([deployments and environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments)). |
| No model is pinned | Enterprise and organization owners decide which models are enabled ([model availability](https://github.com/github/docs/blob/main/content/copilot/how-tos/administer-copilot/manage-for-enterprise/manage-availability-of-default-models.md)); a pinned model breaks when it is disabled or retired. |
| Standalone | The template has no link to any other template or repository. `scripts/check-standalone.sh` enforces it in CI. |

## What runs where

| Need | Copilot / GitHub feature | Source |
|---|---|---|
| Agent instructions | `AGENTS.md`, `.github/copilot-instructions.md`, `.github/instructions/*.instructions.md` | [Customization cheat sheet](https://docs.github.com/en/copilot/reference/customization-cheat-sheet) |
| Practice and workflow skills | `.github/skills/*/SKILL.md`; workflow skills set `disable-model-invocation: true` and are typed as `/name`, except `fix-bug`, which Copilot also loads itself | [Adding skills for Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/create-skills) |
| Custom agents | `.github/agents/*.agent.md` with a `tools` list (`read`, `search`, `edit`, `execute`) | [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration) |
| Guardrail hooks | `.github/hooks/guardrails.json`, `preToolUse` deny or ask, in Copilot CLI and the cloud agent; the cloud agent treats ask as deny and honours only `bash` entries | [Hooks reference](https://docs.github.com/en/copilot/reference/hooks-reference) |
| The same hooks on Windows | Copilot CLI's shell tool there is `powershell`, not `bash`, and it runs a hook's `powershell` entry. Those entries start the same Bash scripts through `scripts/sh.cmd`, so there is one set of rules | [Hooks reference](https://docs.github.com/en/copilot/reference/hooks-reference) (checked 2026-12-23) |
| Cloud agent environment | `.github/workflows/copilot-setup-steps.yml` (job must be named `copilot-setup-steps`) | [Customize the agent environment](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment) |
| Code review on every PR | Ruleset rule `copilot_code_review`; review reads `REVIEW.md` and `AGENTS.md` from the head branch; environment in `copilot-code-review.yml` | [Code review changelog](https://github.blog/changelog/2026-07-17-copilot-code-review-customization-and-configurability-improvements) |
| Agent network access | Cloud agent firewall, settable for the whole organization | [Org firewall settings](https://github.blog/changelog/2026-04-03-organization-firewall-settings-for-copilot-cloud-agent) |
| Limits on Copilot CLI on an engineer's machine | Local sandbox, turned on with `/sandbox enable`. Commands can then write only in the working directory, temporary folders and some caches, and most of the home directory is blocked. Outbound internet stays **on** unless `/sandbox config` or enterprise managed settings restrict it. It covers the commands and tools Copilot runs, not remote MCP servers | [Using local sandboxing](https://docs.github.com/en/copilot/how-tos/cloud-and-local-sandboxes/using-local-sandboxing), [filesystem policies](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/understanding-local-sandboxing) |
| Evals in CI | Copilot CLI `-p` in Actions with `GITHUB_TOKEN` and `copilot-requests: write`, billed to the organization | [Copilot CLI in Actions](https://docs.github.com/copilot/how-tos/copilot-cli/use-copilot-cli-in-actions) |
| Two-person review | Ruleset: required approval, last-push approval, code owners | |

## Things to know

- The cloud agent normally pushes to a new `copilot/` branch, and its workflows wait for **Approve and run workflows**
  ([risks and mitigations](https://docs.github.com/en/copilot/concepts/agents/cloud-agent/risks-and-mitigations),
  checked 2026-12-23). `scripts/ci-gate.sh` recognises its pull requests by that prefix or by the author's name.
- Without the local sandbox, the only limits on Copilot CLI are the hooks and the engineer's own permissions: it can
  read whatever they can, including `.env` files and cloud credentials. Turn it on, or record in
  `docs/engagement/working-agreement.md` why not. Decide again before any session can reach production credentials.
- The hook for shell writes to source files matches patterns (redirects, `tee`, in-place `sed` and `perl`, inline
  scripts). A script that writes files itself gets past it. The CI secret scan and Gate 4 still apply.
- Copilot's skill loader uses a strict YAML parser: a `description` containing `: ` must be quoted.
  `scripts/check-skills.sh` checks this and, when Copilot CLI is installed, asks it which skills fail to load. Its last line says whether Copilot was asked.
- On Windows, a hook with only a `bash` entry runs with the first `bash` on the `PATH`. Without one, or when that is
  WSL's, Copilot refuses the tool call ([tested on Copilot CLI 1.0.98](https://github.com/nrzz/agent-windows-doctor)).
  Give every new hook both entries; `scripts/test-guardrails.sh` fails if one is missing.
- `scripts/run-evals.sh` is meant for the evals workflow, which runs on Linux. Two evals call `python3`, which
  Windows may not have under that name.
- Copilot CLI also reads skills and hooks from other agents' folders in the repository. Keep all configuration in
  `.github/`; `check-standalone.sh` refuses another agent's configuration folder (such as `.claude`).
- Copilot can be allowed to approve pull requests and to count toward required approvals. Leave the second
  setting off: Gate 4 needs a human.
- From 2026-12-30, Copilot code review for licensed members is billed to the organization that owns the repository
  unless an admin saved another choice ([changelog](https://github.blog/changelog/2026-11-25-copilot-code-review-billing-will-default-to-the-organization)).
- A repository transfer moves code, issues and pull requests, not organization settings. The handover checklist
  lists what the customer recreates.
- Not yet proven in a live run (do these on the pilot engagement): that the hooks fire in the cloud agent with the
  argument shapes `scripts/test-guardrails.sh` simulates (eval `035` covers Copilot CLI), and that
  `evals/lib/skill-loaded.sh` detects skill loads in Copilot CLI's JSON output.
