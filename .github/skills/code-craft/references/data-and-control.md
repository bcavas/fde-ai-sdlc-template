# Data and control flow (CC ch. 10 to 19; Clean Code heuristics G16, G19, G25, G28, G29, G33)

## Variables
- Declare and initialise each variable close to where it is first used. Keep references to it close together:
  the shorter the span and live time, the less a reader must remember.
- Give each variable the smallest scope possible. Prefer locals to fields, fields to module state, and avoid globals.
  If you need shared state, hide it behind access functions.
- One purpose per variable. No hidden meanings (e.g. `-1` meaning "not found" inside a count).
- Replace magic numbers and strings with named constants. 0, 1 and empty string are usually fine as-is.
- Use explanatory variables to break up a complex expression into named steps.
- Prefer enums or small types over loose strings and booleans when a value has a fixed set of states.
- Watch numeric edges: integer overflow, division by zero, floating-point equality, and currency in floats.
- Compile or lint with zero warnings. Treat new warnings as defects.

## Conditionals
- Put the normal case first and make it obvious; handle errors and edge cases with early returns.
- State conditions positively; avoid double negatives. Wrap a complex condition in a well-named function or boolean.
- In multi-branch logic, order branches by frequency or by a natural order, and always handle the default case,
  even if only to fail loudly.
- When the same switch over a type appears in several places, consider polymorphism or a lookup table instead.

## Loops
- One loop does one job. Keep the body short; extract it into a function if it grows.
- Make entry and exit conditions obvious. Avoid changing the loop variable inside the body.
- Check the boundaries: first iteration, last iteration, empty collection, one element. Off-by-one is the classic bug.
- Prefer the language's iteration constructs (for-each, map, filter) to manual index arithmetic.

## Complexity budget
- Keep nesting to about three levels. Reduce it with guard clauses, extracted functions or a table.
- Count decision points in a function (if, while, for, and, or, case). Over about ten is a strong prompt to split.
- Table-driven logic often beats long if/else chains for mapping inputs to outputs (CC ch. 18).
