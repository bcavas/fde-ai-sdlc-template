---
name: dependency-safety
description: Load before adding, upgrading or removing a library, package, framework, base image or CI action, or when triaging a vulnerability advisory or scanner finding. Verify the package is real, prefer few boring dependencies, and prioritise vulnerabilities by how easily attacks scale.
---
# Dependency safety

Every library you pull in brings its hazards with it (SCE ch. 3 and 4). Supply chain failures are now third on the
OWASP Top 10. This skill covers choosing, adding and updating dependencies, and deciding how urgent a
vulnerability is. Licence checks are in `fitness-functions`.

## Before you add a package
- **Check it exists and is the one you mean.** Coding assistants invent plausible package names, and attackers
  register those names with malicious code. Look the package up in the registry: exact name, publisher, repository
  link, download count, release history. A brand-new package with a familiar-sounding name is a red flag. Never
  run an install command for a name you haven't checked.
- **Ask if you need it.** The standard library or a dependency the project already has may do the job. Fewer
  dependencies means fewer things to patch.
- **Prefer boring.** Widely used, actively maintained, stable API. A dependency that forces big rewrites on upgrade,
  or whose maintainer has walked away, costs more over time than it saves.
- **One per job.** Don't add a second HTTP client, ORM or JSON library beside the one the project already uses.
- Record a significant new dependency (a framework, a datastore client, anything security-related) in an ADR
  (`architecture-decisions`).

## When you add or upgrade
- Pin exact versions through the ecosystem's lockfile, and commit the lockfile.
- Install from the official registry or the customer's approved mirror, as `docs/engagement/working-agreement.md`
  says. No curl-to-shell installs.
- Run the stack's open-source vulnerability scan and include the result in the pull request, for example
  `osv-scanner`, `npm audit`, `pip-audit`, `cargo audit`, `govulncheck` or `dotnet list package --vulnerable`.
  Add it to `.sdlc/config.env` so `scripts/verify.sh` runs it. If the organization has GitHub's own dependency
  scanning, use it too; the template does not rely on it.
- For container images, use a minimal, pinned base image and don't run as root.
- Upgrades go through the same tests as any change. Good integration tests are what make frequent upgrades safe.

## Keep up to date continuously (SCE ch. 4)
Patching that depends on people remembering doesn't happen: an internal "patch in 48 hours" rule did not stop a
well-known breach caused by a library left unpatched for months. Make upgrades routine and small:
- Automate update pull requests (Dependabot version updates or Renovate), let CI test them, and merge them like any
  other change.
- A release pipeline that can ship any day is also how you ship a security fix the same day (`pipeline-security`).

## Prioritising a vulnerability (SCE ch. 4)
Not every advisory is an emergency. Ask two questions:
1. **Can the attack be automated and scaled?** One request from the internet with no user action means attackers
   will scan for it within days.
2. **How many steps from the attacker's goal?** Remote code execution from one string is one step. "Needs local
   access, a special configuration and precise timing" is many.
Few steps and scalable, on a component that is reachable: an **impending incident**. Patch or mitigate now, and tell
the engagement lead. Many steps or unreachable: **technical debt**. Schedule it and note why it can wait. Isolation
helps: a vulnerable component in a sandbox or behind another check gives the attacker one more step.
Vulnerability researchers' severity ratings are an input, not the answer. Record the decision in the pull request
and in the next release's security handoff ("Dependencies" section).

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 3 (loose coupling, choosing boring
technology), ch. 4 (standardising raw materials, why engineers stay on old versions, automated dependency updates
through CI/CD, patching lessons from Equifax and Log4Shell, prioritising vulnerabilities by scalability and steps to
the attacker's goal, isolation). OWASP Top 10:2025, A03 Software Supply Chain Failures. OpenSSF Best Practices and
AI/ML Working Groups, *Security-Focused Guide for AI Code Assistant Instructions* (2025), on hallucinated and
malicious package names and checking packages before use.
