---
name: debugging-method
description: "Load when something gives the wrong answer, crashes, fails a test or is reported as a bug, before changing any code. Method: reproduce, hypothesise, test the hypothesis, fix the cause, look for siblings. Also inside /fix-bug."
---
# Debugging method

Generic practice from *Code Complete* (2nd ed.), ch. 23. This skill is about *how to think*; the `/fix-bug` workflow is the
repository procedure (failing test first, then lock tests, then fix).

## Mindset
- Assume the defect is in our code until proven otherwise.
- Never guess-and-change. Random edits hide the bug, add new ones, and teach nothing.
- Treat each defect as information about the code: why was this possible, and where else could it happen?

## Find it (the scientific method)
1. **Stabilise.** Reproduce the failure reliably, with the smallest input that triggers it. If it is intermittent,
   find what varies (timing, data, environment, order) until you can trigger it on demand. A reliable repro is
   usually most of the work.
2. **Gather data.** Read the full error, stack trace and logs. Check what changed recently (`git log`, `git diff`,
   dependency updates). Routines with a history of defects are prime suspects.
3. **Form a hypothesis** that explains *all* the observations, not just some. List alternatives too.
4. **Test it.** Design a check that would prove the hypothesis wrong: a focused test, a log line, a breakpoint, an
   assertion. Prefer automated tests, which also become the regression test.
5. **Narrow the region.** Bisect: cut the input in half, comment out half the path, or `git bisect` between a good
   and a bad commit. Widen the region if the bug isn't where you expected.
6. **Repeat** until the cause is confirmed. Time-box quick checks; when the box runs out, switch to a systematic
   brute-force approach (bisect, rebuild from clean, step through) rather than more guessing.
7. **Explain it out loud.** Writing the problem down for the developer, step by step, often reveals the gap.

## Fix it
1. Understand both the problem and the surrounding program before editing. Confirm the diagnosis with the
   failing test.
2. Fix the cause, not the symptom. No special-case `if` for the one failing input.
3. Change one thing at a time, and re-run the tests after each change.
4. Keep the regression test that exposed the defect.
5. Look for similar defects: same pattern elsewhere, same author assumption, same API misuse. Mention any you find.
6. If the bug class could recur, suggest `/lesson`.

## Sources
Code Complete 2nd ed.: ch. 23 (debugging), with reference to ch. 22 (testing) and ch. 8 (debugging aids).
Clean Code: ch. 17 (T5 to T7: test near bugs, patterns of failure are revealing).
