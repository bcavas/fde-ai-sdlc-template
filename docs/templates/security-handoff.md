# Security handoff: release <version>

Prepared by: <name>. Date: <YYYY-MM-DD>. Branch: `release/<version>`. Commit: <sha>.

The enterprise security team reviews and approves outside GitHub. This file is what they receive, and the record of
their decision. `scripts/release-check.sh` fails until every section below is filled.

## Changes in this release
| Pull request | Work item | Summary |
|---|---|---|
| | | |

## Threat model
<Trust boundaries, entry points and data flows this release adds or changes, with the mitigations. Link the spec
sections written with `security-design` and `security-assumptions` (critical functions, assumptions, attacker
decision trees). Summarise any security experiments run for this release and their results (`security-experiments`).>

## Data handled
<Personal, payment or customer data this release reads, stores or sends, and where it is stored.>

## Dependencies
<Dependencies added, removed or upgraded since the last release, with versions and licences, and the dependency
scan result. List each open vulnerability with its triage: impending incident or technical debt, and why
(`dependency-safety`).>

## Scan results
<Output summary of: `scripts/verify.sh`, the secret scan in the verify workflow, Copilot cloud agent validation
findings on agent pull requests, and any other scanner the project runs. Say "none" where a scan found nothing.>

## Deploy and rollback
<The deploy steps the release workflow runs, and the rollback step if the release goes wrong (`release-safety`).>

## Security team decision
<!-- Filled by the release approver after the security team decides. Leave empty until then. -->
Approval reference:
Security reviewer:
Decision date:
Conditions:
