---
name: performance-tuning
description: Load when code is slow, times out, uses too much memory, or you are asked to make it faster or optimise it. Measure first, find the real bottleneck, prefer algorithm and design changes, prove each change with numbers.
---
# Performance tuning

Generic practice from *Code Complete* (2nd ed.), ch. 25 and 26. Performance targets, if any, belong in `spec.md`.

## Ground rules
1. **Correct first, fast second.** Tune only code that is already correct and covered by tests, so you can tell
   if a speed-up broke it.
2. **Have a target.** "Faster" isn't a requirement. Get a number (latency, throughput, memory) from `spec.md` or the
   developer before starting, and stop when you reach it.
3. **Measure, don't guess.** A few hot spots usually account for most of the run time, and intuition
   about where is often wrong. Profile or benchmark before changing anything (CC 25.2, 25.4).
4. **Look up the ladder first.** The big wins are usually not in the code lines: requirements (is the work needed
   at all?), design and data structures, algorithm complexity, I/O and network round trips (batching, caching,
   avoiding N+1 queries), and the platform or configuration. Micro-tuning statements comes last (CC 25.1).
5. **One change at a time, measured.** Record the before and after numbers for each change. Back out any change
   that doesn't produce a meaningful gain; it costs readability for nothing (CC 25.5).
6. **Keep it readable.** Isolate any tuned, unusual code behind a clear function, and comment why it is written that
   way, with the measurement.

## While writing ordinary code
Write clean, well-structured code and pick sensible data structures and algorithms. Don't hand-optimise in
advance; clean, modular code is the easiest to tune later because the hot spot can be rewritten in isolation (CC 25.2).

## Common techniques, once a hot spot is proven (CC ch. 26)
Stop testing once the answer is known (short-circuit), order tests by likelihood, replace repeated computation
with a lookup or a cached value, move invariant work out of loops, avoid repeated allocation in tight loops,
use the right collection for the access pattern, and batch I/O. Re-measure after each one: modern compilers and
runtimes often already do it, and some "optimisations" make things slower.

## Report
State the target, the measurement method, before and after numbers for each change kept, and the changes tried
and reverted. Put the summary in `review.md`.

## Sources
Code Complete 2nd ed.: ch. 25 (code-tuning strategies), ch. 26 (code-tuning techniques).
