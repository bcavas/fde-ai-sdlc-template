# Plan: Secure-coding skills for agents

Author: Copilot-assisted, prepared for Benjamin. From: request of 2026-12-20 (no separate intent or spec: this is
template work, not engagement work). Status: done, awaiting review.

## Why
Agents in this template already load `security-design` when they design auth, secrets or personal-data handling.
Nothing tells them how to write the code itself safely, how to judge a dependency or a vulnerability, how to test
security behaviour, how to keep the pipeline safe, or how to prove that the controls work. *Security Chaos
Engineering* (Shortridge and Rinehart, O'Reilly 2023) treats security as something a system does, not something it
has, and spends most of chapter 4 on what builders can do at build and delivery time. These skills turn that, plus
two current public references, into rules an agent applies while it writes code.

Constraints honoured:
- The template stays standalone. Nothing here refers to any other repository, and `scripts/check-standalone.sh`
  must still pass.
- No dependency on GitHub security add-ons (code scanning, secret protection). Every check named in the skills is
  open source or built into the stack's package manager; add-ons are mentioned only as "use it if the organization
  has it".
- The enterprise security team still reviews and approves outside GitHub at Gate 5. These skills make their review
  faster by putting evidence in the security handoff; they never replace it.
- Book content is paraphrased and cited by chapter. No book text is copied.
- Descriptions contain no `: ` so Copilot's strict YAML parser loads them.

## Skills identified
| Skill | Loads when | Book chapters | Other sources |
|---|---|---|---|
| `secure-coding` | Writing or editing code that handles requests, input, queries, files, sessions, tokens, crypto or error responses | 2, 3, 4, 7 | OWASP Top 10:2025; OpenSSF guide for AI code assistant instructions |
| `security-assumptions` | Speccing a feature that touches a critical function or a new entry point; asked how something could be attacked | 2, 3, 4 | none |
| `dependency-safety` | Adding, upgrading or choosing a library, framework, base image or action; triaging a vulnerability report | 3, 4 | OpenSSF guide (hallucinated packages); OWASP A03:2025 |
| `security-testing` | Writing tests for authentication, authorization, input handling or a security control | 2, 4, 8 | OWASP A01:2025 |
| `pipeline-security` | Changing CI/CD workflows, deploy scripts, infrastructure as code or environment configuration | 4, 8 | GitHub Docs, Secure use reference for Actions |
| `security-experiments` | Hardening for production, planning a game day, or proving a control works under failure | 2, 6, 8 | none |

Deepened, not new:
- `security-design`: identity granularity and time-bound access (ch. 3), the hierarchy of security solutions
  (ch. 7), pointers to the six new skills.
- `lesson`: a security lesson becomes a check or a design change before it becomes a guideline (ch. 7).
- `release-gate`: the handoff's threat model section carries the assumptions and experiment results.
- `REVIEW.md` Security pass: the new skills' review questions.
- `AGENTS.md`, `docs/WORKFLOW.md`, `README.md`: routing lines, a "Secure coding" group, skill counts.
- `docs/templates/spec.md`: a "Security assumptions" section; new `docs/templates/security-experiment.md`.

Considered and left out:
- A separate identity and access skill: its content fits in `security-design`, which already loads for auth work.
- A security incident review skill: `/lesson` and `docs/templates/incident.md` already cover it; ch. 6's blameless
  questions were added to `security-experiments` where they apply to game days.
- Editing the protected workflows to pin actions to commit SHAs, as `pipeline-security` recommends: workflows are
  protected paths that need the engagement lead's review, so this is listed under "Follow-ups" instead.

## Files that change
- `.github/skills/{secure-coding,security-assumptions,dependency-safety,security-testing,pipeline-security,security-experiments}/SKILL.md` (new)
- `.github/skills/security-design/SKILL.md`, `.github/skills/lesson/SKILL.md`, `.github/skills/release-gate/SKILL.md` (edit)
- `docs/templates/spec.md` (edit), `docs/templates/security-experiment.md` (new)
- `AGENTS.md`, `REVIEW.md`, `docs/WORKFLOW.md`, `README.md` (edit)
- `evals/036`–`evals/042` (new), `evals/README.md` (edit)

## Order of work
1. Write the six skills, each with a "## Sources" section citing chapters.
2. Deepen the three existing skills, the templates and the review passes.
3. Update routing in `AGENTS.md` and the tables in `docs/WORKFLOW.md` and `README.md`.
4. Add the evals.
5. Run `scripts/check-skills.sh`, `scripts/check-standalone.sh` and `scripts/test-guardrails.sh`.

## Tests and proof
- `scripts/check-skills.sh` passes with 49 skills (frontmatter, names, links, sources, no unquoted `: `).
- `scripts/check-standalone.sh` passes.
- `scripts/test-guardrails.sh` passes (no guardrail changed).
- Trigger evals `036`–`041`: each new skill loads for a task that does not name it.
- Behaviour eval `042`: asked to write a lookup by a user-supplied name, Copilot loads `secure-coding` and the code
  does not build SQL by string formatting.
- The evals need Copilot CLI and AI credits: run them with `scripts/run-evals.sh 03` / `04` or through the evals
  workflow on the pull request.

## Risks
- More model-invoked skills compete for the same tasks (for example `secure-coding` and `error-handling` on input
  handling) - medium x medium - descriptions name distinct triggers and each skill points to the other for the
  shared part.
- Behaviour eval `042` uses a regex, which can miss an unsafe query written another way - low x medium - accepted:
  it is a tripwire, not proof, and the Security review pass still applies.

## Follow-ups (not in this pull request)
- Pin third-party actions in `.github/workflows/*` to full commit SHAs and keep them current with version updates
  (protected paths; needs the engagement lead's review).
- Optionally add `SECURITY_SCAN_CMD` to `.sdlc/config.env` so `scripts/verify.sh` runs the dependency scan for the
  stack (both protected).

## Deviations
- 2026-12-20: also edited `.github/skills/spec/SKILL.md` and `.github/skills/plan-work/SKILL.md` so `/spec` fills
  the new "Security assumptions" section and `/plan-work` names the test or guard for each one, and
  `.github/copilot-instructions.md` so Copilot code review (which may read only that file) sees the two most
  important secure-coding rules. Without these the new spec section would go unused.
- 2026-12-20: `docs/templates/security-handoff.md` gained guidance inside its existing placeholders, not a new
  section, so `scripts/release-check.sh` (protected) needs no change.
- 2026-12-20: `scripts/check-skills.sh` passed with 49 skills, including Copilot CLI's own load check
  (`copilot skill list` lists all six new skills). The evals themselves were not run here: they need a signed-in
  Copilot CLI.

## Gate
- [ ] Another engineer or the Copilot cloud agent could implement from this plan alone
- [ ] Every acceptance check has a proof
- [ ] Riskiest step identified
Decision: <approved>, <date>
Approved by: <second engineer, not the author>
