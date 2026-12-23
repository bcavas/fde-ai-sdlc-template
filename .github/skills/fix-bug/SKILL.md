---
name: fix-bug
description: Load before fixing any reported bug, review finding, failed check of behaviour, or batch of them ("fix all seven"). Reproduce each one as a failing test, commit the tests, lock test files, then fix the code.
argument-hint: "[bug description or work item folder]"
---
# Fix a bug, test first

Input: the text after the command, or the bugs and findings you were asked to fix.

1. If there is no work item for this bug and it is more than a one-line fix, suggest `/intent` first. Small bugs
   can proceed on their own `work/NNNN-fix-slug` branch with a GitHub issue and no intent, spec or plan.
   `scripts/gate-check.sh` accepts such a branch if it has a reproduction commit, a commit message linking the
   issue, and only `test`, `fix`, `docs`, `review`, `chore` and `lesson` commits. Don't mix in feature work: once a
   branch has a reproduction, any other commit that touches a test file fails the check.
2. Investigate with the `debugging-method` skill: stabilise the failure, then confirm a hypothesis before changing
   code. Reproduce the bug as an automated test. Run it and confirm it fails **for the reason you expect**. Show
   the failure output.
   For a batch, write one failing test per bug or finding and see each one fail before fixing any of them.
3. Commit the tests alone, with this exact subject: `test(NNNN): reproduce <bug>` (one commit per bug, or one for
   the batch), and the line `Issue: #<number>` in the body.
4. Turn on fix mode: `touch .sdlc/fix-mode`. While it exists, a hook blocks edits to test files.
5. Fix the code until the new tests and `scripts/verify.sh` pass. Do not edit any test. If you believe the test is
   wrong, stop and tell the engineer.
6. Ask the engineer to remove `.sdlc/fix-mode` (the hook asks before the `rm`; in the cloud agent it is refused, so
   the engineer removes it in a follow-up commit).
7. Look for the same defect elsewhere (same pattern, same misuse) and list any you find.
8. Commit the fix: `fix(NNNN): <bug>`. If this bug class could recur, suggest `/lesson`.

## Sources
The AI-native SDLC playbook (Anthropic), Stage 4, "Give Claude a feedback loop": reproduce the bug as a failing
test, commit it, then fix the code with test files locked. *Code Complete* 2nd ed. (McConnell, 2004): ch. 23
(debugging: stabilise the error, fix the cause, look for similar defects).
