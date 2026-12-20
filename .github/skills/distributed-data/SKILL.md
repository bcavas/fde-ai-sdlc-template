---
name: distributed-data
description: "Decide data ownership and consistency once data is replicated, cached, partitioned or shared by services: eventual vs strong, read-your-writes, conflicts, transactions. Use when adding a datastore, replica, cache or second writer."
---
# Data across machines

Generic practice from *Foundations of Scalable Systems* and *Fundamentals of Software Architecture*. Record the
choice of datastore and consistency model as an ADR (`architecture-decisions`).

## Ownership first (FSA ch. 13, 17, 18)
- Each piece of data has one owning component that writes it. Others read through that component's interface or
  from a copy it publishes. Two services writing the same table are one service with extra steps.
- A single shared database is a fine, simple choice for a monolith or a few coarse services; just know it couples
  them, and that schema changes then need coordination.

## Pick the consistency each piece needs (FSS ch. 10-12)
- Once data is replicated for scale or availability, you must choose how replicas stay in step. During a network
  partition a system can keep answering (availability) or keep replicas agreeing (consistency), not both (CAP).
  In normal operation the trade is latency against consistency.
- Decide per data set, not per system. Account balances, stock counts and unique usernames usually need strong
  consistency; view counts, feeds and recommendations can be eventually consistent.
- **Eventual consistency** means readers can see stale data for an inconsistency window. State how long is
  acceptable and design the UI for it.
- **Read your own writes:** after a user changes something, show them their change, even if others see it later.
  Route their reads to the primary or the replica that took the write, or keep the value client-side.
- **Tunable consistency:** with N replicas, writing to W and reading from R where R + W > N gives you reads that
  see the latest acknowledged write, at the cost of latency.

## Conflicts (FSS ch. 11)
- Concurrent writes to different replicas conflict. **Last writer wins** is simple and silently loses updates;
  wall clocks across nodes are unreliable judges. Use it only where losing an update is acceptable.
- Where updates must not be lost, use versioning (version vectors, compare-and-set, optimistic locking with a
  version column) and resolve conflicts in application logic, or choose data types that merge safely.

## Transactions (FSS ch. 12; FSA ch. 17)
- Strong consistency across nodes needs coordination: two-phase commit blocks if the coordinator fails at the
  wrong moment, and consensus-based databases cost latency. Prefer keeping a transaction inside one database.
- Across services, use a saga with compensating actions (`distributed-resilience`) or redraw the boundary so the
  transaction lives in one component.

## Before adding a datastore
Ask what the current one cannot do, with a measurement. Each extra store is another thing to back up, secure,
migrate and keep consistent. Check the data model and query patterns fit (key-value, document, wide-column,
relational), because NoSQL stores push join and query work into the application (FSS ch. 10, 13).

## Sources
*Foundations of Scalable Systems* (Gorton, 2022): ch. 10 (scaling relational databases, NoSQL data models, CAP),
ch. 11 (eventual consistency, inconsistency window, read your own writes, tunable consistency, quorums, replica
repair, last writer wins, version vectors), ch. 12 (strong consistency, two-phase commit and its failure modes,
consensus), ch. 13 (choosing among distributed databases). *Fundamentals of Software Architecture* (Richards and
Ford, 2020): ch. 13 (database partitioning in service-based architecture), ch. 17 (data isolation, transactions and
sagas), ch. 18 ("where should data live?").
