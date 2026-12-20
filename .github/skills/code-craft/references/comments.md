# Comments and self-documenting code (CC ch. 32; Clean Code ch. 4, heuristics C1 to C5)

## First, make the code explain itself
Before writing a comment, try a clearer name, an explanatory variable, or an extracted function. Good structure
and names are the primary documentation.

## Comments worth writing
- **Intent and reasons:** why this approach, why not the obvious alternative.
- **Non-obvious constraints:** a regulatory rule, a performance trade-off, a workaround for a library bug (link it).
- **Warnings:** "not thread-safe", "slow: runs a full scan".
- **Public API contracts:** what callers can rely on, inputs, outputs, errors.
- **A summary** above a block whose purpose is hard to see at a glance.
- **TODOs** only with an owner or ticket, and not as a substitute for finishing the work in scope.

## Comments to delete or never write
- Comments that repeat the code, journal or changelog comments (git has history), attribution or bylines.
- Commented-out code.
- Obsolete or misleading comments. A wrong comment is worse than none: update or delete it in the same change.
- Closing-brace markers and banner separators; they signal the function is too long.
- Mandatory boilerplate comments on every function with nothing to say.

## Upkeep
When you change code, read the comments around it and fix any your change made untrue.
