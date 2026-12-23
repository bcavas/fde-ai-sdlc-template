---
name: distributed-resilience
description: "Make calls over a network or queue survive partial failure: timeouts, retries with backoff, idempotency keys, duplicate and poison messages, circuit breakers, bulkheads, sagas. Use when code calls a remote service or broker."
---
# Resilience across the network

Generic practice from *Foundations of Scalable Systems* and *Fundamentals of Software Architecture*. For errors
inside one process use `error-handling`; this skill covers what changes once a call leaves the process.

## Assume the network fails (FSA ch. 9; FSS ch. 3)
- A remote call can succeed, fail, or **leave you not knowing**. A timeout does not tell you whether the other side
  did the work. Design every remote operation for that third case.
- Latency is never zero and bandwidth is never free: avoid chatty designs that need many round trips per user
  action, and fetch only what you need.
- There is no shared clock across machines. Don't order events or resolve conflicts by comparing wall-clock
  timestamps from different nodes without accepting that they drift.

## Every remote call (FSS ch. 3, 9)
1. **Set a timeout.** Never wait forever. Check SDK clients too: some default to none. List each call in the plan's
   "Remote calls" table. Base it on the dependency's observed p99, not a guess.
2. **Retry only what is safe to repeat,** a few times, with exponential backoff, plus random jitter (common practice beyond the book) so clients don't
   retry in lockstep. Do not retry validation or auth errors.
3. **Make state-changing operations idempotent.** The client sends a unique idempotency key; the server records
   processed keys and returns the original result for a repeat. Store the key and the state change in the same
   transaction, or a crash between them causes either a double apply or a lost update. Keys can expire after a
   retention window.
4. **Fail fast under stress.** Use a circuit breaker around a dependency that is slow or failing, so callers stop
   piling on and it can recover; return a fallback or a clear error meanwhile.
5. **Contain the damage.** Give a heavy or risky dependency its own bounded pool of threads or connections
   (bulkhead), so a surge on one endpoint can't starve the others. Slow responses spread upstream as back pressure
   and turn one overloaded service into a cascade.

## Messaging (FSS ch. 7, 14; FSA ch. 14)
- Most brokers deliver **at least once**. Consumers must tolerate duplicates (idempotency keys again); publishers
  that retry can create them too.
- Acknowledge a message only after its work is durably done. Persist queues whose loss matters.
- Cap redeliveries (three to five is common) and move the message to a **dead-letter queue**; alert on it and keep
  enough context to replay. A poison message that is redelivered forever takes a consumer down with it.
- Ordering is usually guaranteed only within a partition or queue. If order matters, key by the entity.

## Workflows across services (FSA ch. 14, 17)
- Avoid distributed transactions. If two parts always need to commit together, they probably belong in one
  component: fix the boundary first.
- When a multi-step workflow must span services, use a saga: each step has a compensating action that undoes it,
  and the workflow's state is explicit and observable. Compensation is a business action ("refund"), not a rollback.
  Orchestration vs choreography, saga shapes and state machines are in `distributed-workflows`.
- Decide where workflow errors go: a mediator or a workflow-error processor, not silent logs.

## Prove it
Add tests that simulate the third case: the dependency times out after doing the work, the message arrives twice,
the consumer crashes before acknowledging. These are the bugs that only show in production otherwise.

## Sources
*Foundations of Scalable Systems* (Gorton, 2022): ch. 3 (partial failures, retries, idempotency keys, at-least-once
and exactly-once, time in distributed systems), ch. 7 (message persistence, competing consumers, exactly-once
processing, poison messages and dead-letter queues), ch. 9 (cascading failures, fail fast, circuit breaker,
bulkhead), ch. 14 (event-driven processing). *Fundamentals of Software Architecture* (Richards and Ford, 2020):
ch. 9 (fallacies of distributed computing), ch. 14 (error handling and preventing data loss in event-driven
systems), ch. 17 (sagas, compensating transactions, "fix granularity instead").
