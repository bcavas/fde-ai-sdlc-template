---
name: release-gate
description: Prepare Gate 5 for a production release. Collect what the enterprise security team needs into a security handoff file, check it, and explain how the release approver records their sign-off.
argument-hint: "[release version, e.g. 1.4.0]"
disable-model-invocation: true
---
# Gate 5: security sign-off before production

Input: the release version after the command.

The enterprise security team reviews and approves code outside GitHub. This skill prepares their package and the
record of their decision. It never deploys.

1. Create branch `release/<version>` from `main` if it does not exist; otherwise check it out.
2. List the pull requests merged since the previous release tag, with their work items.
3. Create `docs/releases/<version>/security-handoff.md` from `docs/templates/security-handoff.md` and fill every
   section from the repository: the pull requests, the threat model sections of the specs involved
   (`security-design`) with their security assumptions and attacker decision trees (`security-assumptions`), the
   results of any security experiments run for this release (`security-experiments`), the dependency decisions
   (`dependency-safety`), the dependency list and what changed in it, the results of `scripts/verify.sh`, the
   secret scan, any Copilot validation findings, the deploy steps and the rollback step (`release-safety`).
   Leave the "Security team decision" section empty.
4. Run `scripts/release-check.sh <version>`. Before the security team decides it should report only the empty
   decision section as missing. Fix anything else it reports.
5. Commit `release(<version>): security handoff`, push, and open a pull request to `main`.
6. Tell the engineer the next steps, which are done by people, not by Copilot:
   - Send the handoff file to the security team through their normal channel.
   - When they decide, the release approver fills the "Security team decision" section with their approval
     reference, reviewer name and date, and merges the pull request after a second engineer approves it.
   - Running the release workflow then stops at the `production` environment until the release approver
     approves it. `scripts/release-check.sh` runs again inside that job and fails without the approval reference.
