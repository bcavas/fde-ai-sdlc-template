---
name: distributed-workflows
description: Load when a business process spans several services, queues, external systems or long waits (hours to days) - checkout, onboarding, approvals, order fulfilment. Orchestration vs choreography, saga shapes, compensation, workflow state machines.
---
# Distributed workflows

Generic practice from *Software Architecture: The Hard Parts*, *Learning Domain-Driven Design*, *Practical Process
Automation* and *Building Microservices*. Single calls across the network (timeouts, retries, idempotency) are in
`distributed-resilience`; event shapes are in `event-design`.

## First, question the workflow (HP ch. 7, 12; BM ch. 6)
- If several steps must always succeed or fail together, the cheapest fix is often a boundary change: keep them in
  one component with one database transaction. Distributed transactions (two-phase commit) are fragile; avoid them.
- Only distribute the workflow when the steps genuinely belong to different owners or systems.

## Orchestration or choreography (HP ch. 11)
- **Orchestration:** one component (an orchestrator or process manager) tells each participant what to do and
  tracks the state. Easy to see, change and handle errors; the orchestrator is a coupling point.
- **Choreography:** each participant reacts to events and emits its own. Loose coupling and good scale; the overall
  flow lives nowhere, so errors and changes are hard to reason about.
- Rule of thumb: orchestrate when there are many steps, complex error handling or the order matters to the
  business; choreograph short, simple flows with few failure modes. Whoever holds the workflow state is coupled to
  every step.

## Pick the saga shape knowingly (HP ch. 12)
The Hard Parts sorts sagas by three choices: communication (synchronous or asynchronous), consistency (atomic or
eventual) and coordination (orchestrated or choreographed). Two practical defaults:
- **Orchestrated, asynchronous, eventual** ("parallel saga") for most business processes that can show
  "pending" to users.
- **Orchestrated, synchronous, eventual** ("fairy tale saga") when callers need an answer in the request but can
  accept compensation later.
Atomic consistency across services is the costly corner of the space (heavy coupling, slow); choose it only with an
ADR.

## Compensation and state (HP ch. 12; LDDD ch. 9; BM ch. 6)
- Every step that changes state has a **compensating action** that undoes its business effect ("refund payment",
  "release stock"). It is a new action, not a rollback; it can fail too, so make it idempotent and retryable.
- Order steps so the ones most likely to fail, or hardest to compensate, run early; irreversible steps (send email,
  ship) run last.
- Make the workflow's state explicit: a saga state machine with named states and transitions, persisted, so a crash
  resumes rather than restarts, and you can answer "where is order 42?".
- Model timeouts as transitions: what happens if a step never answers?

## Long-running processes (PPA ch. 1-4)
- Processes that wait for humans, partners or timers for hours or days need durable state, timers, retries,
  versioning of in-flight instances and an operations view. Past a handful of steps, a **workflow engine**
  (BPMN-based or code-first) usually beats hand-rolled state tables. That choice is architecturally significant:
  write an ADR (`architecture-decisions`).
- Keep the process model readable by the business; keep the code for each task outside it.

## Prove it
Tests for the failure paths: a step fails after an earlier step succeeded (compensation runs), a step times out, a
compensation fails and is retried, a duplicate event arrives mid-flow.

## Sources
*Software Architecture: The Hard Parts* (Ford, Richards, Sadalage and Dehghani, 2021): ch. 7 (granularity
integrators: database transactions, workflow), ch. 11 (orchestration and choreography, workflow state management,
trade-offs), ch. 12 (transactional saga patterns, saga state machines, techniques for managing sagas). *Learning
Domain-Driven Design* (Khononov, 2021): ch. 9 (saga, process manager). *Practical Process Automation* (Rücker,
2021): ch. 1 (long-running processes), ch. 2 (workflow engines), ch. 3 (BPMN, model or code, versioning), ch. 4
(orchestrating services and humans). *Building Microservices* 2nd ed. (Newman, 2021): ch. 6 (two-phase commits,
sagas, saga failure modes, implementing sagas).
