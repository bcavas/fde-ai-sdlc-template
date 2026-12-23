# Review instructions

Read by Copilot code review on every pull request, by the `reviewer` agent, and by `/gate`. Human reviewers use the
same passes. A Copilot review never replaces the human approval Gate 4 requires.

## Passes
Run six passes and tag each finding with its pass:
- **Bugs:** logic errors, broken edge cases, regressions, missing error handling.
- **Security:** injection, auth gaps, secrets or PII in code or logs, unsafe dependencies. Check the changed code
  against the security skills: authorization per record and deny by default, no string-built queries or shell
  commands, no home-made auth or crypto, fail closed, quiet errors at security boundaries (`secure-coding`); each
  new package exists, is pinned and was scanned, and any open advisory is triaged (`dependency-safety`); negative
  tests for every new entry point, including another user's or tenant's record (`security-testing`); workflow
  changes use least-privilege tokens, pinned actions and no untrusted input in scripts (`pipeline-security`); the
  spec's security assumptions still hold after this diff (`security-assumptions`). A new guard needs a test that
  feeds it the real bad case, through the real build or pipeline, and sees it fail.
- **Customer:** the change respects the customer's compliance and data rules in
  `docs/engagement/working-agreement.md`: no production data in fixtures or logs, data stays in the agreed regions,
  nothing that would block the handover (a dependency on our organization's accounts, secrets or services).
- **Compliance:** the diff matches the work item's `spec.md` and `plan.md`; deviations are recorded in `plan.md`.
- **Craft:** the changed code against the coding skills in `.github/skills/`: names and functions (`code-craft`),
  structure and dependencies (`code-design`), failure paths (`error-handling`), test quality (`test-design`),
  and the smell list in `.github/skills/refactoring/references/smells.md`. Only the changed lines and what they
  touch, not pre-existing code.
- **Architecture:** the change against `docs/adr/` and the architecture skills: does it cross a component boundary
  or add a dependency an ADR forbids (`component-boundaries`), make a significant choice without an ADR
  (`architecture-decisions`), call a remote service without timeouts, idempotency or failure handling
  (`distributed-resilience`), or add a second writer, cache or replica without a consistency decision
  (`distributed-data`)? Does it break an API or event contract without a version plan (`api-design`,
  `event-design`), add an unattended process with no logs, health check or alert (`observability`), open a new
  entry point or handle secrets or personal data without the checks in `security-design`, or change a schema in a
  way the previous release can't run against, with no rollback step (`release-safety`)?

## Severity
- **Important:** would break behaviour, leak data, or breach the spec. Must be fixed or explicitly accepted before merge.
- **Nit:** style, naming, small readability points.

Craft findings are usually Nits. Raise one to Important when it hides a bug or blocks the next change: a swallowed
error, unvalidated input at a trust boundary, shared mutable state across threads or requests, a missing test for
an acceptance check or error path, or a new module whose interface leaks what it should hide.

Customer findings are always Important.

Architecture findings are Important when the change contradicts an accepted ADR, adds a dependency cycle between
components, or retries a remote write that is not idempotent, makes a breaking API or event-schema change without a new
version, logs a secret or personal data, or ships a destructive schema change with no rollback step. A significant choice with no ADR is Important until
one is written.

Security findings are Important when they allow access to another user's or tenant's data, build a query or shell
command from input, add a package nobody checked exists, disable or bypass a security control, or put untrusted
input into a workflow script.

## Cap the nits
Report at most five nits; summarise the rest as a count.

## Always flag
- Any change to a test file in a bug-fix branch, outside a `test(NNNN): reproduce` commit.
- Any change to `.github/` (skills, agents, hooks, workflows, CODEOWNERS), `.sdlc/`, `AGENTS.md` or `REVIEW.md`
  (agent configuration and guardrails: say what behaviour it changes).
- A pull request whose author also approved its intent, spec or plan.
- `AGENTS.md` statements the diff makes untrue.

## Do not report
- Anything `scripts/verify.sh` already enforces (formatting, lint rules).
- Generated files: <list paths per project>.
