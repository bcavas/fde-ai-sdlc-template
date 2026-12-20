---
name: code-craft
description: "Load before writing, editing, fixing or reviewing any code, even a small function or script. Construction rules: naming, function size and arguments, variables and scope, conditionals and loops, comments. Any language."
---
# Code craft: writing readable code

Generic practice distilled from *Code Complete* (2nd ed.) and *Clean Code*. Project rules in `AGENTS.md`
and the language's own idioms win over anything here. Formatting is the formatter's job (`FORMAT_CMD`), not yours.

The one goal behind every rule: **keep the amount a reader must hold in their head small.**
Code is read far more often than it is written, so optimise for the next reader (CC ch. 5, 34; Clean Code ch. 1).

## While writing

1. **Names carry the meaning.** A name says what a thing is or does in the problem's terms, is long enough to
   need no decoding, and is used for one concept only across the codebase. Details: [naming](references/naming.md).
2. **A function does one job at one level of abstraction.** Its name states that job completely; if the
   honest name needs "and", split it. Keep arguments few, avoid boolean "mode" flags, and do not hide side
   effects. Details: [functions](references/functions.md).
3. **Variables live short, single-purpose lives.** Declare them where first used, give them the smallest scope,
   initialise them at declaration, and never reuse one for a second meaning. Replace magic numbers and strings
   with named constants. Details: [data and control flow](references/data-and-control.md).
4. **The normal path reads straight down.** Handle errors and edge cases early (guard clauses), keep nesting
   shallow, state conditions positively, and name complex conditions with a well-named boolean or function.
   Details: [data and control flow](references/data-and-control.md).
5. **Comments say why, never what.** First try to make the code say it (a better name, an extracted function).
   Keep comments for intent, non-obvious constraints, warnings and public API contracts. Delete commented-out
   code; git remembers it. Details: [comments](references/comments.md).
6. **Leave it a little cleaner.** When you touch a file, fix one small thing nearby (a name, a dead branch) if it
   is in scope for the change. Bigger clean-ups go through the `refactoring` skill (Clean Code ch. 1).

## Writing a new non-trivial function (Pseudocode Programming Process, CC ch. 9)

1. State in one or two sentences what it does, its inputs, outputs, and what it does on bad input.
2. Check whether the standard library or existing project code already does it. Reuse beats rewriting.
3. Decide how you will test it (see the `test-design` skill), and write that test first when practical.
4. Sketch the steps as plain-language comments at the level of intent, not code. If a step is hard to describe,
   the design is not ready: go back and think, or split it into its own function.
5. Fill in code under each step. Keep the sketch lines that still explain *why*; delete those that just repeat the code.
6. Re-read it as a stranger would. If you would not accept it in review, iterate before moving on.

## Self-check before you call it done

- Could you explain every name to someone who has not seen the code?
- Does each function do exactly what its name says, and nothing else?
- Is anything duplicated that should be one function or constant?
- Is the deepest nesting three levels or fewer? If not, is there a reason?
- Is there dead code, unused parameters, or a TODO you could resolve now?
- Would `scripts/verify.sh` still pass?

## Where the two books disagree (defaults for this template)

- **Function length.** Clean Code pushes for very small functions; Code Complete cites studies where longer
  routines (up to roughly 100 to 200 lines) were not more error-prone, and argues the logic should set the length
  (CC 7.4). Default: split when a function does more than one job or mixes abstraction levels, not to hit a line
  count. Treat over about 50 lines as a prompt to look, not a rule.
- **Comments.** Clean Code treats most comments as a failure to express code; Code Complete values intent-level
  comments. Default: comment *why*, at intent level, and prefer code that removes the need for a *what* comment.

## Sources
Code Complete 2nd ed.: ch. 5 (managing complexity), 7 (routines), 9 (PPP), 10 to 19 (data and control), 31 to 32
(layout, self-documenting code), 34 (themes). Clean Code: ch. 1 to 5, 17 (heuristics C, F, G, N).
