# Architecture decision records

One file per architecturally significant decision: `NNNN-short-slug.md`, written from
`docs/templates/adr.md`. Numbers are sequential and never reused. The `architecture-decisions` skill says what
counts as significant and how to write one.

- Never rewrite the decision of an accepted ADR. Write a new ADR that supersedes it and change the old one's status
  to `Superseded by NNNN`.
- Link ADRs from the `spec.md` or `plan.md` that needed them, and from the fitness function that enforces them.
- Commit an ADR on the work item's branch as `adr(NNNN): <title>`.

| # | Title | Status |
|---|---|---|
