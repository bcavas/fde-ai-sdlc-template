# Releases

One folder per production release: `docs/releases/<version>/security-handoff.md`, created by `/release-gate` from
`docs/templates/security-handoff.md`. The release workflow will not deploy a version whose handoff file has no
security team approval reference (`scripts/release-check.sh`).
