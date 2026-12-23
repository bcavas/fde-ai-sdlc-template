---
name: test-design
description: Load before writing, adding or reviewing tests or test cases (unit, integration, pytest, jest...). Which cases to cover (boundaries, bad data, error paths) and what makes a test clean, fast and trustworthy.
---
# Test design

Generic practice from *Code Complete* (2nd ed.), *Clean Code*, *Mastering API Architecture* and *Building
Microservices*. The project's test command lives in
`.sdlc/config.env` (`TEST_CMD`); follow the project's existing framework and layout. For bug fixes, the
`/fix-bug` workflow (failing test first, test files locked during the fix) takes precedence.

## Write tests early
Write the test before or alongside the code, not after. It costs about the same, finds design problems sooner, and
forces you to pin down what "correct" means (CC ch. 22; Clean Code ch. 9, three laws of TDD). For each acceptance
check in `spec.md`, `plan.md` names the test that proves it.

## Choosing cases (CC ch. 22)
Work through this list and write a case for each one that applies:
1. **Each requirement** and each acceptance check has at least one test.
2. **Each branch** of the logic is exercised at least once (every if/else, every case, every loop taken zero, one
   and many times). Use a coverage tool to find gaps, not as a target.
3. **Boundaries:** minimum, maximum, just below and just above each limit, and empty/one/many for collections.
   Also combinations of inputs that together hit a limit.
4. **Bad data:** wrong type, missing, too long, negative, zero, malformed, duplicate, and hostile input at trust
   boundaries.
5. **Error paths:** each failure the code is supposed to handle (timeouts, missing files, service errors) produces the
   specified behaviour.
6. **Normal, middle-of-the-road values** so you know the common case works.
7. **Compatibility:** old data formats, previous API versions, migrations, if they apply.
8. **Near past bugs:** defects cluster. When you find one, add tests around it, not only for it.

## Where expected values come from
- Write expected values from the spec, or the source it cites, **before** running the code. Values copied from the
  code's own output only prove that it does what it does.
- If there are too many to write by hand and you must generate them, have a sample checked against the source by
  someone who has not seen the output, and record the sample and its result in `plan.md`.

## Clean tests (Clean Code ch. 9)
- **Test code is production code.** Keep it readable; dirty tests get deleted, then the code rots.
- **One concept per test,** named for the behaviour it checks (`rejects_expired_token`), arranged as
  set up, act, check.
- **F.I.R.S.T.:** fast, independent (no order dependency or shared state), repeatable in any environment,
  self-validating (pass or fail, no reading logs), and timely (written with the code).
- Build small helpers or builders so each test reads in the problem's language, not in setup noise.
- Test through public behaviour, not private internals, so refactoring doesn't break tests.
- Keep test data simple enough to check by hand; test data has bugs too.
- No sleeps or real clocks where you can inject time; no network in unit tests.

## Tests across a service boundary (MAA ch. 2; BM ch. 9)
Once code talks to another service or publishes an API, the unit-level rules above are not enough:
- **Contract tests** check that a provider still honours what its consumers rely on. With consumer-driven
  contracts, each consumer records its expectations and the provider's build verifies them, so a breaking
  change fails the provider's build, not production. Prefer them to large end-to-end suites.
- **Component (service) tests** run one service with its real HTTP layer and stubbed dependencies. Use a stub
  server driven by the dependency's contract rather than hand-rolled mocks that drift.
- **Integration tests** against the real database or broker run in a disposable container (Testcontainers or
  similar), not a shared environment.
- **End-to-end tests** are slow and flaky; keep a handful for the most valuable journeys and accept that most
  confidence comes from the layers below.

## Never
- Skip, delete or weaken a failing test to get green. Fix the code, or tell the developer the test is wrong.
- Leave an ignored or disabled test without a note; it is an open question about the requirements (Clean Code T4).
- Assert on nothing, or only that "no error was thrown", when behaviour can be checked.

## Sources
Code Complete 2nd ed.: ch. 22 (developer testing), 20 (quality landscape). Clean Code: ch. 9 (unit tests),
ch. 17 (heuristics T1 to T9). *Mastering API Architecture* (Gough, Bryant and Auburn, 2022): ch. 2 (test pyramid,
contract testing, component tests, stub servers, Testcontainers, end-to-end tests). *Building Microservices* 2nd ed.
(Newman, 2021): ch. 9 (service tests, flaky end-to-end tests, consumer-driven contracts).
