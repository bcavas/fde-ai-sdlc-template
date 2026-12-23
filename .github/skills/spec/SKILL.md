---
name: spec
description: Turn an accepted intent.md into spec.md with requirements, design, acceptance checks and flagged concerns.
argument-hint: "[work item folder, e.g. docs/work/0003-login; defaults to the current branch's item]"
disable-model-invocation: true
---
# Write the spec

Target: the text after the command; if empty, the folder matching the current `work/NNNN-slug` branch.

1. Read `intent.md`. If its Decision is not "accept" with an "Approved by" name that differs from the author,
   stop and say so.
2. Read `AGENTS.md` and `docs/engagement/working-agreement.md`, and explore the codebase enough to design against
   what exists. For wide searches, use the `researcher` agent.
3. Apply the skills that fit and list them under "Skills applied". For the Non-functional section use
   `architecture-characteristics`. If the design adds a component, service, datastore or integration, also apply
   `architecture-style`, `component-boundaries` and, as they fit, `system-integration`, `deployment-models`,
   `distributed-data`, `distributed-resilience`, `scalability` and `security-design`. If the work touches a critical
   function or adds an entry point, apply `security-assumptions` and fill the spec's "Security assumptions" section. Draft an ADR
   (`architecture-decisions`) for each significant choice and link it from the Design section.
4. Write `spec.md` next to the intent from `docs/templates/spec.md`:
   - Every requirement traces to the intent.
   - No requirement hides two behind "and" or "or"; split it (R1a, R1b).
   - Fill "Failure paths" for every remote call and saved change, including a failure of the recovery itself. Each
     one gets an acceptance check.
   - Every acceptance check can be verified by a command, test or screenshot without asking anyone.
   - Under "Flagged concerns", list anything that conflicts with a constraint, the customer's compliance rules, a
     skill or sound practice, and anything you are unsure of. Prefer flagging over guessing.
   - Answer or carry forward every open question from the intent.
5. Commit `spec(NNNN): <title>` and push. Gate 2 is decided by a second engineer who did not write the spec; tell
   the author to request that review, and stop.
