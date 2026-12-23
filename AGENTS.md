# <Engagement name>

<One sentence: what this system is, which customer it is for, and who will run it after handover.>

## Commands
Real commands live in `.sdlc/config.env`. Fill them in on day one.
- Verify everything: `scripts/verify.sh` (healthy output ends with `VERIFY: PASS`)
- On Windows, in PowerShell, run every script here through Git Bash: `scripts\sh.cmd scripts/verify.sh`. Never `bash ...`.

## Verifying your work
- Run `scripts/verify.sh` before reporting any task complete, and paste the last lines of its output.
- If a test fails, fix the code, not the test. Never skip, delete or weaken a failing test.
- Fixing a bug, a review finding or a batch of them → `fix-bug`: one failing test each, committed before any fix.
- For UI work, compare against the mock or screenshot in `spec.md` and iterate.

## How work flows here
- Follow `docs/WORKFLOW.md`. Work items live in `docs/work/NNNN-slug/` and each has a GitHub issue.
- For anything beyond a trivial change, work from an approved `plan.md`. Approved means a second engineer
  approved it: the author never approves their own intent, spec, plan, ADR or pull request.
- Use the edit and create tools, not the shell, for every file under version control: the hooks that catch secrets,
  locked tests and formatting only see those tools.
- If implementation departs from `plan.md`, update its "Deviations" section in the same commit.
- One branch per work item: `work/NNNN-slug`. Changes reach `main` only through a reviewed pull request.
- Never deploy to production from a session. Production is deployed by `.github/workflows/release.yml` after
  Gate 5, the enterprise security team's sign-off.

## Engagement
- Customer: <name>. Customer technical owner: <name>. Engagement lead: <name>.
- Working agreement, RACI and the customer's compliance rules: `docs/engagement/working-agreement.md`.
- Customer data: never copy production data into a dev, test or agent environment unless the working agreement
  says it is allowed. Use synthetic or masked data.

## Architecture
<Top-level folders and what lives in each. Keep to five lines.>
Decisions are recorded in `docs/adr/`; read the relevant ADR before changing what it covers.

## Conventions
<Language/framework versions, style rules that matter, naming.>
- Generic engineering practice lives in skills under `.github/skills/`. Rules written here win over them.
- Load the matching skill before you start, even for small tasks: writing or editing code → `code-craft`;
  input, I/O or errors → `error-handling`; tests → `test-design`; a bug or wrong result → `debugging-method`;
  clean-up → `refactoring`; slow code → `performance-tuning`; async or threads → `concurrency`;
  remote calls → `distributed-resilience`; a design or technology decision → `architecture-decisions`;
  an API → `api-design`; events or messages → `event-design`; business concepts → `domain-modeling`;
  logs, metrics or alerts → `observability`; auth, secrets or personal data → `security-design`;
  deploys, flags or schema changes → `release-safety`; replacing existing code → `incremental-migration`;
  multi-step processes across services → `distributed-workflows`.
- Secure coding: code that handles requests, input, queries, files, sessions, tokens, crypto or error responses →
  `secure-coding`; a feature touching a critical function or a new entry point → `security-assumptions`; adding,
  upgrading or triaging a dependency → `dependency-safety`; tests for auth, access or input → `security-testing`;
  CI/CD, deploy scripts or infrastructure as code → `pipeline-security`; proving a control works under failure →
  `security-experiments`.
- Engagement work: customer interviews or requirements → `customer-discovery`; connecting to the customer's
  systems → `system-integration`; where and how it is hosted per customer → `deployment-models`; a status update,
  executive summary or decision request → `stakeholder-communication`; runbooks and leaving → `handover`;
  turning one-off work into a reusable asset → `productize-learnings`; team roles and ways of working →
  `working-agreements`; delivery performance → `delivery-metrics`.

## Things Copilot gets wrong
<Add a line when the same mistake happens twice. Remove lines that stop being true.>

## Guardrails (enforced by hooks in .github/hooks and by GitHub settings)
- Edits to paths in `.sdlc/protected-paths` (guardrails, workflows, CODEOWNERS and the check scripts) are blocked.
  To propose one, put a tested version in `docs/work/<item>/proposed/<same path>`; a person applies it with
  `scripts/apply-proposed.sh`.
- Writes containing likely secrets are blocked.
- While `.sdlc/fix-mode` exists, edits to test files are blocked.
- Pushes to `main`, force pushes, production deploys and shell writes to source files ask first in
  Copilot CLI and are refused in the cloud agent. Branch rulesets reject direct pushes to `main` in any case.
