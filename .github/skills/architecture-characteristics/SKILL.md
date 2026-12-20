---
name: architecture-characteristics
description: Pick a system's top architecture characteristics (scalability, availability, security, deployability...) and make each a measurable target with a proof. Use when writing non-functional requirements or starting a new system.
---
# Architecture characteristics

Generic practice from *Fundamentals of Software Architecture* and *Foundations of Scalable Systems*. The project's
own `spec.md` and `docs/adr/` win over anything here. Use this while writing the Non-functional section of
`spec.md`, and before choosing an architecture style.

## What counts (FSA ch. 4)
A characteristic is architectural only if all three hold: it is not domain behaviour, it forces a structural
choice, and the system fails its purpose without it. "Pages load fast" is a requirement; "must serve 50x normal
load for the last ten minutes of a sale" shapes the structure.

## Find them (FSA ch. 5)
1. **Translate the developer's goals.** Business words map to characteristics, usually several at once:
   time to market means agility, testability and deployability together; "never lose an order" means
   reliability, recoverability and auditability, not just performance.
2. **Read the requirements for numbers:** users, data volume, peak versus average load, response targets,
   retention, regulatory needs.
3. **Ask about the implicit ones** nobody writes down but everyone assumes: security, maintainability,
   observability, cost, and burst patterns (everyone acts in the last hour before a deadline).
4. **Keep the list short and pick the top three.** Every characteristic you design for adds complexity and
   fights the others (security costs performance, consistency costs availability). Aim for the least worst
   architecture, not the best one. A system built for everything is built for nothing (FSA ch. 4, 5).

## Make each one measurable (FSA ch. 6; FSS ch. 1)
- Replace adjectives with targets: "p99 under 300 ms at 200 requests/s", "restore from backup in under 1 hour",
  "deploy in under 10 minutes with no downtime". Prefer percentiles to averages.
- Distinguish **performance** (how fast one request is) from **scalability** (how throughput holds as load grows).
  They can pull against each other: caching state in memory speeds a request but cuts capacity (FSS ch. 1).
- Name the check that will prove it. If it can be automated, plan a fitness function (see the `fitness-functions`
  skill). If it can't, say how it will be observed (load test, dashboard, restore drill).

## Decide the scope (FSA ch. 7)
Characteristics apply per **architecture quantum**: a piece that deploys independently and works on its own,
including the data store it needs. If every part needs the same characteristics, one quantum (a monolith)
is enough. If parts genuinely need different ones (a public catalogue that must scale, an admin tool that must not),
that is the strongest reason to split, and an input to the `architecture-style` skill.

## Output
In `spec.md` under Non-functional, write one line per characteristic:
`N#: <characteristic> - <measurable target> - <scope: whole system | component> - proof: <test, fitness function or observation>`.
Mark the top three. List characteristics you deliberately are not designing for under "Alternatives considered",
so the trade-off is on record.

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 4 (characteristics defined, trade-offs and
least worst architecture), ch. 5 (identifying characteristics, domain-concern translation), ch. 6 (measuring),
ch. 7 (scope, architecture quanta). *Foundations of Scalable Systems* (Gorton, 2022): ch. 1 (scalability versus
performance, availability, security and manageability trade-offs).
