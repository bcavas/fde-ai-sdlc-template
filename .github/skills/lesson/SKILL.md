---
name: lesson
description: Record a lesson after a mistake, bug or incident; promote repeat mistakes into AGENTS.md and add a regression eval.
argument-hint: "[what went wrong]"
disable-model-invocation: true
---
# Record a lesson

Input: the text after the command.

1. Ask what happened and why, if not already clear. For incidents, also fill `docs/templates/incident.md` into the
   work item folder.
2. Add an entry at the top of `docs/lessons.md` using the format in that file.
3. Search `docs/lessons.md` for an earlier entry about the same mistake. If one exists, propose a one-line rule
   for "Things Copilot gets wrong" in `AGENTS.md`. For a repeat, also use `systems-thinking` to name the structure
   that keeps producing it.
4. If the mistake was the agent's, add a regression case to `evals/` (see `evals/README.md`).
   For a security lesson, prefer a fix that does not rely on people remembering: remove the hazard, swap in a
   safer method, or add an automatic check (a test from `security-testing`, a guard from `pipeline-security`),
   before a written rule in `AGENTS.md`.
5. If fixing the root cause needs real work, offer to start `/intent` with this lesson as input.
6. If the lesson is useful beyond this engagement, note it for the retro (`productize-learnings`).
7. Commit: `lesson: <title>`.
