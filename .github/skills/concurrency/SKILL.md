---
name: concurrency
description: Load before writing or changing code with threads, async/await, asyncio, promises, workers, queues, locks or parallel requests. Limit shared state, bound concurrency, keep critical sections small, shut down cleanly, test for races.
---
# Concurrency

Generic practice from *Clean Code*, ch. 13 and appendix A. Language specifics (memory models, async runtimes) win;
read the project's existing concurrency code before adding more.

## Before you add concurrency
Concurrency decouples *what* happens from *when*. It can improve throughput and responsiveness, but it always adds
complexity, and bugs often don't reproduce. Use it only when there is a measured need (see `performance-tuning`)
or the domain is concurrent by nature (servers, UIs, pipelines).

## Design rules
1. **Keep concurrency code separate** from business logic. Thread, task and lock management is a responsibility
   of its own (single responsibility).
2. **Limit shared mutable data.** Share as little as possible; protect what you must share behind one owner.
   Prefer passing copies or immutable values, and message passing (queues, channels) over shared variables.
3. **Make units of work independent.** Each worker should be able to run with only its own data.
4. **Know your library.** Use the language's thread-safe collections, executors, async primitives and
   cancellation tokens rather than hand-rolled ones.
5. **Know the execution model you are using:** producer-consumer, readers-writers, or contention for a limited
   resource (the dining-philosophers family). Each has known failure modes: deadlock, livelock, starvation.
6. **Keep critical sections small** and avoid calling several synchronised methods on the same object in a row;
   the gap between them is a race. If you must, lock around the whole sequence or make it one operation.
7. **Acquire locks in a consistent order** to break circular waits (Clean Code appendix A), and avoid holding a lock while calling unknown code or doing I/O.
8. **Plan shutdown from the start.** Decide how every worker learns to stop, how in-flight work is finished or
   abandoned, and add timeouts so shutdown cannot hang.
9. **In async code** (a template addition; the book predates mainstream async/await), never block the event loop with synchronous I/O or CPU-heavy work, always await or handle
   every task's result and errors, and propagate cancellation.

## Testing concurrent code
- Get the logic working single-threaded first, then add concurrency.
- Treat a one-off, unexplained failure as a likely race, not a "cosmic ray".
- Make the concurrency configurable (thread counts, pool sizes) so tests can vary it, and run with more threads
  than cores to shake out interleavings.
- Run tests repeatedly and on different platforms or loads; add jitter or instrumentation to force different orders.
- Use race detectors and thread sanitisers when the toolchain has them.

## Sources
Clean Code: ch. 13 (concurrency), appendix A (concurrency II). Code Complete 2nd ed.: ch. 8 (defensive
programming, for error handling in workers).
