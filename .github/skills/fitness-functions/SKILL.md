---
name: fitness-functions
description: "Turn architecture rules into automated checks run by the test or lint command: no cycles, allowed dependencies, contracts, size and latency budgets. Use when an ADR or spec needs enforcing or module boundaries keep eroding."
---
# Fitness functions

Generic practice from *Fundamentals of Software Architecture*, *Foundations of Scalable Systems* and *Building
Evolutionary Architectures*. The playbook
treats a skill as advisory; a fitness function is the deterministic check behind an architecture rule.

## What one is (FSA ch. 6)
Any mechanism that objectively checks how well the system meets an architecture characteristic: a unit test, a
dependency analyser, a metric with a threshold, a load test, a monitor. It is a viewpoint on existing tools, not
a framework to install.

## Which to write first
Ranked by value for a small project:
1. **No dependency cycles between top-level modules.** Cycles are the fastest route to a big ball of mud, and code
   review spots them too late (FSA ch. 6).
2. **Allowed dependencies:** domain modules don't import each other's internals; inner layers don't import outer
   ones; only one module talks to each external service.
3. **Contract checks:** public API or event schemas match the published contract.
4. **Budgets:** function complexity, module size, bundle size, query count per request, p99 latency in a smoke test.
5. **Timeouts on remote calls:** flag HTTP calls with no timeout or abort signal, and SDK clients created without one.
   A text check misses calls hidden inside an SDK, so the plan's "Remote calls" table lists those.
6. **Operational checks** (only once deployed): health endpoints, a restore drill, error-rate alerts (FSS ch. 16).

## Classify it (BEA ch. 2; SAM ch. 2)
- **Atomic or holistic:** one characteristic in isolation (a cycle check) or several together (latency under load
  while a dependency fails). Most of yours will be atomic; holistic ones run before releases.
- **Triggered, continual or temporal:** on each build, always running in production (a monitor), or on a
  schedule ("is any dependency older than a year?", "has this flag outlived its removal date?").
- **Static or dynamic:** a fixed threshold, or one that depends on context (allowed latency rises with load).
- Treat them as a checklist that guides, not a stick: a failing check starts a conversation or an ADR.

## Useful structural measures (BEA ch. 4; HP ch. 4)
- **Afferent and efferent coupling** per module (who depends on it, what it depends on), and **instability** =
  efferent / (afferent + efferent). Stable modules should be abstract; a module that is both concrete and depended
  on by everything is painful to change.
- **Distance from the main sequence** (how far a module is from the balance of abstractness and instability) flags
  modules that are useless (abstract, nobody uses them) or painful (concrete and widely used).
- **Open-source license check:** fail the build when a new dependency's license isn't on the allowed list.

## How to add one
- Write it in the project's own language and test framework, under `tests/architecture/` (or the stack's
  equivalent), so the existing `TEST_CMD` or `LINT_CMD` in `.sdlc/config.env` runs it and `scripts/verify.sh`
  enforces it. Do not change `verify.sh` or `config.env` for this; they are protected for a reason.
- Prefer an established analyser for the stack (for example an import-linter, dependency-cruiser, ArchUnit-style
  library or the compiler's module system) over a hand-written grep. Use the simplest thing that fails loudly.
- **See it fail.** A new guard needs a test that feeds it the real bad case, through the real build or pipeline, and sees it fail.
  A check that has only ever passed may be unable to fail: a marker it searches for can be stripped by the bundler.
- Make the failure message say which rule broke and which ADR or spec line it protects.
- Keep fast, narrow checks (one rule each) in the `verify.sh` path. Run slow, broad ones (load tests, restore
  drills) before a release, and say so in the spec's proof column.
- Thresholds: start from today's value and ratchet toward the target, so the check passes on day one and blocks
  regressions.

## Link it up
- Reference the fitness function from the ADR's Compliance section and the spec's N# line.
- If a check fails during a build, fix the code or write a superseding ADR. Never loosen the check to get green;
  that is the same rule as "fix the code, not the test".

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 6 (measuring characteristics: operational,
structural and process measures; governance; fitness functions such as cycle checks, distance from the main
sequence and layer rules), ch. 19 (ADR compliance section). *Foundations of Scalable Systems* (Gorton, 2022):
ch. 16 (automation and observability). *Building Evolutionary Architectures* 2nd ed. (Ford, Parsons, Kua and
Sadalage, 2022): ch. 2 (fitness function categories), ch. 4 (code-based fitness functions, coupling metrics, legality
of open-source libraries, fitness functions as a checklist). *Software Architecture Metrics* (Ciceri et al., 2022):
ch. 2 (the fitness function testing pyramid). *Software Architecture: The Hard Parts* (Ford, Richards, Sadalage and
Dehghani, 2021): ch. 4 (afferent and efferent coupling, abstractness, instability, distance from the main sequence).
