# Functions and routines (CC ch. 7; Clean Code ch. 3, heuristics F1 to F4, G30, G34)

## Good reasons to create a function
Reducing complexity is the main one: hide details behind a name so the caller reads at a higher level. Others:
removing duplication, isolating something likely to change, hiding an awkward expression or a sequence that must
happen in order, and making a test seam. Even a two-line operation can deserve a function if the name clarifies.

## Shape
- **One job, completely described by its name.** If the honest name needs "and" or "or", split it.
- **One level of abstraction.** Don't mix "charge the customer" with string-index fiddling in the same body.
  Order functions so each is followed by the ones it calls (reads top to bottom like an outline).
- **Strong cohesion, loose coupling.** Each function's connections to others should be few, visible and simple.
  Avoid relying on shared mutable state or on the caller having called something else first.
- **Arguments:** fewer is better. Above three, consider grouping related ones into a type. Keep parameter order
  consistent across similar functions. Every parameter is used. Do not reuse an input parameter as a scratch variable.
- **No flag arguments.** A boolean that switches behaviour means two functions in one; split them.
- **No output arguments** where a return value would do. Prefer returning a result.
- **Command-query separation.** A function either changes state or answers a question, not both.
- **Return a valid value on every path,** or signal the error explicitly (see the `error-handling` skill).

## Smells that say "redesign this function"
A name you can't make honest, a body with comment-headed "sections", deep nesting, many local variables,
long parameter lists, setup the caller must do before calling it, and dead parameters or dead functions.
