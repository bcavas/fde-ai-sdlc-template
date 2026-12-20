---
name: architecture-style
description: Choose or review the overall architecture style and top-level partitioning (modular monolith, microkernel, event-driven, microservices...). Use when starting a system, adding a service, or splitting or merging deployables.
---
# Choosing an architecture style

Generic practice from *Fundamentals of Software Architecture* and *Foundations of Scalable Systems*. An accepted ADR
in `docs/adr/` wins over anything here. Record the choice as an ADR (see `architecture-decisions`).

## Inputs first (FSA ch. 18)
Do not pick a style until you know: the domain's main workflows, the top three characteristics
(`architecture-characteristics`), where data must live, and the operating reality. On an engagement that last one
dominates: every extra deployable is something the customer's team must deploy, monitor, secure and pay for after
handover.

## Decide in this order (FSA ch. 18)
1. **Monolith or distributed?** If one set of characteristics fits the whole system, stay with one deployable.
   Split only when parts truly need different characteristics (scale, availability, security, release cadence).
   Fashion, CV value and "we might need it" are not reasons.
2. **Top-level partitioning: technical or domain?** Technical layers (UI, logic, data) are familiar but most
   changes cut across every layer. Partitioning by domain or workflow keeps a typical change in one place and is
   the better default; layers can still exist inside each domain component (FSA ch. 8, 10).
3. **Where does data live?** In a distributed design decide which part owns each piece of data and how other parts
   get it. Shared databases couple services back together (FSA ch. 13, 17; see `distributed-data`).
4. **Synchronous or asynchronous?** Default to synchronous calls; they are easier to build, test and debug. Use
   asynchronous messaging where it buys responsiveness, decoupling or load levelling, and accept its error-handling
   cost (FSA ch. 14, 18).

## Defaults for forward deployed engagements
- Start with a **modular monolith**: one deployable, partitioned by domain, with enforced module boundaries
  (`component-boundaries`, `fitness-functions`). It keeps the option to extract a service later.
- Reach for **microkernel** when the product is a core plus customer- or platform-specific plug-ins, and
  **pipeline** for one-way data transformation jobs.
- Treat **microservices, space-based and orchestration-driven SOA** as last resorts unless the customer already runs them well: they buy
  independent scale and deploy at a high operational and consistency cost (FSA ch. 15-17; FSS ch. 9).
- Before going distributed, re-read the eight fallacies of distributed computing (network reliable, zero latency,
  infinite bandwidth, secure, fixed topology, one administrator, free transport, homogeneous network). Each one
  you would violate needs a design answer (FSA ch. 9; `distributed-resilience`).

## Watch for
- **Big ball of mud:** no discernible structure. Usually the result of no style decision at all (FSA ch. 9).
- **Architecture sinkhole:** layers that only pass requests through. Fine for a minority of requests; a sign the
  layering is wrong if it is most of them (FSA ch. 10).
- **Distributed monolith:** services that must deploy together or call each other synchronously in long chains.
  You pay for distribution and get none of its benefits.

The style trade-offs are summarised in [references/styles.md](references/styles.md).

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 2 (trade-off analysis), ch. 8 (technical
versus domain partitioning, monolith versus distributed), ch. 9 (foundations, fallacies of distributed computing),
ch. 10-17 (individual styles), ch. 18 (choosing a style). *Foundations of Scalable Systems* (Gorton, 2022): ch. 2
(scaling an architecture step by step), ch. 9 (microservices and their costs).
