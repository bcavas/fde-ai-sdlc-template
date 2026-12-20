---
name: pipeline-security
description: Load before creating or changing a CI/CD workflow, deploy or release script, infrastructure as code, container build, or environment and access configuration. Least-privilege tokens, pinned actions, no untrusted input in scripts, configuration as code instead of manual console changes.
---
# Pipeline security

The build and deploy pipeline can write to everything you ship, which makes it a favourite target (SCE ch. 8).
Automated, repeatable delivery is also how you ship a security fix in hours instead of weeks (SCE ch. 4).
In this template `.github/workflows/*` and the release scripts are protected paths: an agent proposes the change in
the pull request description or a separate file, and an engineer applies it, reviewed by the engagement lead
(CODEOWNERS). Deploy steps and rollback are in `release-safety`.

## GitHub Actions workflows (GitHub Docs, Secure use reference)
- **Least-privilege token:** set `permissions: contents: read` at the top of every workflow and grant more per job,
  only where needed.
- **Pin third-party actions to a full commit SHA**, with the version in a comment, and keep them current with
  automated update pull requests. A tag can be moved to point at different code.
- **No untrusted input in `run:`.** Issue titles, branch names, pull request bodies and commit messages are
  attacker-controlled. Pass them through `env:` and quote the variable; never write `${{ github.event... }}`
  straight into a shell script.
- **Be careful with `pull_request_target` and `workflow_run`.** Never check out and run a fork's code in them with
  secrets or a write token available.
- **Secrets:** from GitHub secrets or environment secrets only, scoped to the environment that needs them. Prefer
  short-lived cloud credentials through OIDC over long-lived keys. Mask any derived sensitive value. Never echo a
  secret, even for debugging.
- **Production** deploys only from the `production` environment with required reviewers. In this template that is
  Gate 5, after the enterprise security team's approval is recorded.

## Configuration as code (SCE ch. 4)
- Infrastructure, access policies and security settings live in version-controlled files, reviewed like code. No
  manual console changes ("ClickOps"): they drift, can't be reviewed, and are hard to reproduce or undo.
- Benefits to rely on: an audit trail, environments that don't drift apart, fast redeploy of a compromised
  workload, policies such as least privilege applied the same way every time.
- Scan the configuration files, not live production. An open-source IaC scanner run in `scripts/verify.sh` (for
  example Checkov, tfsec or Trivy config) catches public buckets and wide-open security groups before they exist.
- Identities: one per service or job, with only the permissions it needs. Shared identities accumulate the
  permissions of everything that uses them (SCE ch. 3).

## Make the pipeline itself trustworthy (SCE ch. 4 and 8)
- Every step that matters is automated. A manual step is one a tired person will eventually do differently.
- Write down any manual security step you still have ("PasteOps") so it can be scripted next.
- Developers and agents don't need direct write access to registries or clusters; the pipeline does that.
- Decide what happens when a security tool in the pipeline is down: block the merge, or allow it and alert. Choose
  on purpose, and test it (`security-experiments`).
- Never print environment variables wholesale in logs. Build logs are often readable by more people than the
  secrets are.

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 3 (identity granularity and least
privilege), ch. 4 (automating security checks through CI/CD, manual deploys and ClickOps as tight coupling,
continuous delivery's resilience benefits, PasteOps, configuration as code and its security benefits, scanning
configuration instead of production), ch. 8 (security chaos experiments for build pipelines: credentials in code and
configuration, automation server access, tool outages). GitHub Docs, *Secure use reference* for GitHub Actions
(docs.github.com/en/actions/reference/security/secure-use): least-privilege `GITHUB_TOKEN`, pinning to commit SHAs,
script injection, `pull_request_target`, masking secrets.
