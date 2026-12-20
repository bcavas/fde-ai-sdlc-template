---
name: refactoring
description: Load when asked to refactor, clean up, tidy, simplify, rename or restructure code, or make it easier to read or change. Smells that justify it and a small-steps, behaviour-preserving process.
---
# Refactoring safely

Generic practice from *Code Complete* (2nd ed.) and *Clean Code*. For a quick clean-up pass over the current diff,
the bundled `/simplify` command also works; this skill supplies the smell catalogue and the safety rules.

## Refactoring means behaviour does not change
Refactoring changes structure only. Never mix it with a feature or a bug fix in the same commit: do one, commit,
then the other. A "refactor" that changes behaviour is a rewrite and needs a work item (CC ch. 24).

## When it is worth it
Refactor when a smell gets in the way of the change you are making now, or when the same area keeps causing bugs.
The full catalogue, with what to do about each, is in [smells](references/smells.md). The most common:
duplicated code, long or deeply nested functions, a class with more than one job, long parameter lists, the same
switch in several places, a change that forces edits in many files ("shotgun surgery"), data that always travels
together but isn't a type, functions more interested in another class's data than their own, poor names, and
speculative code "for later".

Don't refactor code you are not otherwise touching, without tests, or right before a release.

## Process (CC 24.4, "Refactoring safely"; Clean Code ch. 14 to 16)
1. **Make sure tests cover the behaviour** you are about to restructure. If they don't, write characterisation
   tests first that pin current behaviour, and commit them.
2. **List the steps** you intend to take, in the plan or a scratch note. Park unrelated ideas in a "later" list
   instead of acting on them.
3. **Take one small step** (rename, extract function, move, inline, introduce parameter object...).
4. **Run the tests** (`scripts/verify.sh` or the narrowest relevant subset) after every step. If they fail, undo
   the step rather than debugging forward.
5. **Commit** at each green point, so any step can be reverted alone.
6. Scale caution to risk: interface changes, database changes and anything touching error handling get extra
   review. Mention them in `review.md`.
7. Stop when the change you actually need is easy. Don't polish beyond that.

## Never
- Use "refactoring" as cover for untested rewrites or for code-and-fix.
- Change tests and production code in the same step, except for pure renames.
- Leave the build red between steps.

## Sources
Code Complete 2nd ed.: ch. 24 (refactoring, including the reasons-to-refactor and refactoring-safely checklists).
Clean Code: ch. 1 (the boy scout rule), ch. 14 to 16 (successive refinement case studies), ch. 17 (smells and heuristics).
