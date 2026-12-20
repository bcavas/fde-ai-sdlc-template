---
name: event-design
description: Load before publishing or consuming events or messages - designing an event schema, adding a topic or queue, changing event fields, or syncing data between services via a broker. Event types, schema contracts, outbox.
---
# Event design

Generic practice from *Building Event-Driven Microservices*, *Building an Event-Driven Data Mesh* and *Learning
Domain-Driven Design*. Delivery guarantees, duplicates and dead-letter queues are in `distributed-resilience`;
multi-step processes built from events are in `distributed-workflows`.

## Know what kind of event it is (BEDM ch. 2; EDDM ch. 3)
- **Notification (unkeyed or keyed fact):** "OrderPlaced, id 42". Small; consumers call back for details. Couples
  consumers to the producer's API.
- **Entity or state event (event-carried state transfer):** the full current state of the entity, keyed by its id.
  Consumers build their own local copy and never call back. Lets a log be compacted to the latest per key.
- **Domain event inside a model:** a fact the business cares about, named in past tense in the ubiquitous language
  (`domain-modeling`). Internal events and published events are different contracts: translate at the boundary.
- Choose deliberately per stream and document it next to the schema.

## Design rules (BEDM ch. 3)
- Tell the whole truth: an event must make sense on its own, without guessing what it implies.
- One event definition per stream. Mixing shapes in one stream pushes parsing logic into every consumer.
- Keep events single-purpose; split a "kitchen sink" event that serves unrelated consumers.
- Use the narrowest accurate types (enums, timestamps with zones, money as amount plus currency).
- Keep them small; put large payloads in storage and reference them.
- Don't use events as semaphores or commands in disguise ("PleaseProcessNow"); that is RPC over a broker.
- Involve the likely consumers in the design, the same as for an API.

## The schema is a contract (BEDM ch. 3; BM ch. 5)
- Use an explicit schema (Avro, Protobuf, JSON Schema) committed in the repository, with comments on meaning.
- Evolve compatibly: add optional fields with defaults; don't remove, rename or retype fields consumers use.
  Check compatibility mechanically in CI (a schema registry or a schema diff), and fail the build on a break.
- A breaking change gets a new stream or a new versioned event type, with the old one run in parallel until
  consumers move (same playbook as `api-design`).

## One writer per stream (BEDM ch. 2)
- Each event stream has exactly one producing service: the owner of that data. Others consume and build their own
  read models. Two writers to one stream means nobody owns its correctness.

## Publish reliably (LDDD ch. 9; BEDM ch. 4)
- Writing to the database and publishing to the broker are two systems; doing both directly loses or duplicates
  events on a crash. Use the **transactional outbox**: write the event to an outbox table in the same transaction as
  the state change, and relay it to the broker afterwards. Or use change-data capture on the owner's database.
- When liberating data from a system you can't change, prefer change-data capture over polling queries, and
  publish a cleaned public schema rather than the raw table shape.

## Consumers (EDDM ch. 3; BEDM ch. 2)
- Consumers own their projections: materialise the state they need, rebuildable from the stream.
- Expect eventual consistency and design the user experience for it (`distributed-data`).

## Sources
*Building Event-Driven Microservices* (Bellemare, 2020): ch. 2 (event structure: unkeyed, entity and keyed events,
materializing state, single writer principle), ch. 3 (data contracts, explicit schemas, schema evolution, breaking
changes, designing events), ch. 4 (data liberation, change-data capture, outbox tables, isolating internal data
models). *Building an Event-Driven Data Mesh* (Bellemare, 2023): ch. 3 (state events and event-carried state
transfer, materializing and aggregating events). *Learning Domain-Driven Design* (Khononov, 2021): ch. 9 (model
translation, outbox). *Building Microservices* 2nd ed. (Newman, 2021): ch. 5 (schemas, structural vs semantic
breakage).
