---
name: error-handling
description: Load before writing code that reads a file, user input, config, env vars or the network, or that raises, catches or reports errors. Rules for validating input, exceptions vs result values, null handling and error messages.
---
# Error handling and defensive programming

Generic practice from *Code Complete* (2nd ed.) and *Clean Code*. If the project has an error-handling
convention in `AGENTS.md`, follow it; consistency matters more than any single rule here (CC 8.3).

## Decide the policy first
For the code you are touching, know (or ask, and record in `AGENTS.md`) two things:
- **Correctness or robustness?** Should it stop rather than return a wrong answer (payments, data writes), or keep
  going with a safe fallback (UI rendering, telemetry)? (CC 8.3)
- **One error mechanism.** Exceptions, result/either types, or error returns: use what the language and project
  already use. Don't mix styles in one module.

## Rules
1. **Barricade at trust boundaries.** Validate everything that enters from outside (user input, files, network,
   environment, other services) once, at the edge: type, range, length, format, and malicious content such as
   injection payloads. Inside the barricade, code may assume clean data (CC 8.5).
2. **Assertions are for things that can never happen** if the code is correct (preconditions, postconditions,
   invariants). Never use them for expected runtime failures, and never put required side effects inside them (CC 8.2).
3. **Fail loudly during development.** Make bugs hard to overlook: crash on unknown cases in a switch, fail
   tests on unexpected logs. Decide deliberately what stays in production (CC 8.6 to 8.7, "offensive programming").
4. **Handle errors where you can do something useful,** otherwise let them propagate. Never swallow an error with
   an empty catch block; if ignoring is truly right, say why in a comment (CC 8.4).
5. **Raise errors at the caller's level of abstraction.** Translate low-level failures (a socket error) into
   something meaningful for the caller (`PaymentGatewayUnavailable`). Define error types by how callers will
   handle them, not by where they came from (Clean Code ch. 7).
6. **Give context.** Error messages and logs say what was attempted, with which identifiers, and why it failed,
   so it can be diagnosed without a debugger. Never put secrets or personal data in them, and don't reveal
   internals to end users (CC 8.4, security).
7. **Don't return null, don't pass null.** Return an empty collection, an optional/maybe type, or a "special case"
   object; or raise. Each null return becomes a check every caller must remember (Clean Code ch. 7).
8. **Keep the normal flow clean.** Put the try/catch (or equivalent) around a whole operation in its own
   function, so the main logic reads without error plumbing (Clean Code ch. 3, 7).
9. **Clean up on every path.** Release files, locks and connections in finally/defer/using/with blocks.
10. **Check every error return.** An unchecked error code is a silent bug.

## Self-check
- Where is the trust boundary for this change, and is all input validated there?
- What happens on each failure path? Is there a test for at least the main ones?
- Is any error caught and dropped? Any null returned to a caller?
- Would the log line or message let you diagnose the failure at 2 a.m., without leaking secrets?

## Sources
Code Complete 2nd ed.: ch. 8 (defensive programming). Clean Code: ch. 3 (error handling is one thing), ch. 7 (error
handling), ch. 17 (G3, G4, G26).
