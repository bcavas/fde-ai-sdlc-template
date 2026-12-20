---
name: fix-bug
description: Fix a bug test-first. Reproduce it as a failing test, commit the test, lock test files, then fix the code.
argument-hint: "[bug description or work item folder]"
disable-model-invocation: true
---
# Fix a bug, test first

Input: the text after the command.

1. If there is no work item for this bug and it is more than a one-line fix, suggest `/intent` first. Small bugs
   can proceed on a `work/NNNN-fix-slug` branch with a GitHub issue.
2. Investigate with the `debugging-method` skill: stabilise the failure, then confirm a hypothesis before changing
   code. Reproduce the bug as an automated test. Run it and confirm it fails **for the reason you expect**. Show
   the failure output.
3. Commit the test alone: `test(NNNN): reproduce <bug>`.
4. Turn on fix mode: `touch .sdlc/fix-mode`. While it exists, a hook blocks edits to test files.
5. Fix the code until the new test and `scripts/verify.sh` pass. Do not edit any test. If you believe the test is
   wrong, stop and tell the engineer.
6. Ask the engineer to remove `.sdlc/fix-mode` (the hook asks before the `rm`; in the cloud agent it is refused, so
   the engineer removes it in a follow-up commit).
7. Look for the same defect elsewhere (same pattern, same misuse) and list any you find.
8. Commit the fix: `fix(NNNN): <bug>`. If this bug class could recur, suggest `/lesson`.
