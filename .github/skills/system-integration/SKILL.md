---
name: system-integration
description: Load when connecting to a customer's existing systems - reading data from a legacy database or API, syncing data between systems, wrapping a system you cannot change, or choosing between queries, change-data capture and an outbox for getting data out.
---
# Integrating with customer systems

Generic practice, in our own words, drawn from *Learning Domain-Driven Design*, *Building Event-Driven
Microservices*, *Monolith to Microservices* and *Practical Process Automation* (see Sources). For the call itself
(timeouts, retries, idempotency) also load `distributed-resilience`; for events also `event-design`.

## Treat their system as a black box you do not control (PPA ch. 4; MTM ch. 3)
- Assume you cannot change it, it will change without notice, and it will be down at the worst moment. Find out
  who owns it, how changes are announced, its maintenance windows and its rate limits, and write them in the spec.
- Every call to it is a remote call: give it a row in the plan's "Remote calls" table (timeout, retry, what the user
  sees when it fails, test), including calls made inside a vendor SDK.
- Never write to another system's database directly. Use its API, its files or its events, even when database
  access would be faster to build. Direct writes break the owner's invariants and block their upgrades.
- Reading from a replica or a reporting view is acceptable when the owner agrees and the staleness is stated.

## Protect your model with an anticorruption layer (LDDD ch. 4)
- Put translation between their model and yours in one place: a module or service that speaks their protocol
  and terms on one side and your domain's on the other. Nothing else in the codebase imports their client or
  their data types.
- Validate everything that crosses it. Their data is untrusted input (`error-handling`), however internal it is.
- Contract-test the layer against recorded responses from the real system (`test-design`), so a change on their
  side fails a test instead of a customer workflow.

## Getting data out (BEDM ch. 4; MTM ch. 4)
Choose by how fresh the data must be and how much you can change the source:
- **Query on demand:** simplest; only when their system can take the load and the latency is acceptable.
- **Scheduled extract:** batch export or bulk API; fine for reporting and when hours of staleness are acceptable.
  Make each run idempotent and record a high-water mark.
- **Change-data capture:** read the source database's log to publish changes, with the owner's agreement. Fresh
  and non-intrusive, but it exposes their internal schema; put the anticorruption layer right after it.
- **Outbox:** when you can change the source, write the event to an outbox table in the same transaction as the
  change and publish from there. Avoids the dual-write problem of updating a database and a broker separately.
- Record the choice and the staleness the business accepted as an ADR (`architecture-decisions`).

## Migrating off a legacy system
- Move one capability at a time behind an interception point and keep the old path working until the new one is
  proven (`incremental-migration`).
- Decide which system is the source of truth for each piece of data at each step, and write it down.

## Watch for
- Integration discovered late: list every system the work touches in the spec, with an owner and a contact.
- Shared credentials: use a service account per integration, stored in the customer's secret store.
- "Temporary" direct database access that is still there at handover.

## Sources
*Learning Domain-Driven Design* (Khononov, 2021): ch. 4 (integrating bounded contexts, anticorruption layer, open
host service). *Building Event-Driven Microservices* (Bellemare, 2020): ch. 4 (integrating with existing systems,
change-data capture, outbox). *Monolith to Microservices* (Newman, 2019): ch. 3-4 (splitting the monolith, data
access patterns). *Practical Process Automation* (Rücker, 2021): ch. 4 (integrating systems you do not control).
