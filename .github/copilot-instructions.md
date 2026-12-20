# Copilot instructions

The full instructions for this repository are in `AGENTS.md` at the root. Read it first. The rules that matter
most, repeated here for surfaces that read only this file (such as Copilot code review):

- Work comes from an approved `plan.md` in `docs/work/NNNN-slug/`. Record departures under "Deviations".
- `scripts/verify.sh` must end in `VERIFY: PASS` before work is called done.
- Fix the code, not the test. Never skip, delete or weaken a failing test.
- The author of a spec, plan, ADR or pull request never approves it. Gates are in `docs/WORKFLOW.md`.
- Never deploy to production from a session. Production goes through `.github/workflows/release.yml` after the
  enterprise security team's sign-off (Gate 5).
- Never put secrets or customer production data in code, logs, fixtures or prompts.
- Code that handles input, queries, files, sessions, tokens or crypto follows `.github/skills/secure-coding`:
  authorize per record, parameterise queries, no home-made auth or crypto, fail closed. Check that every package
  you add exists in its registry before installing it (`dependency-safety`).
- Reviews follow `REVIEW.md`.
