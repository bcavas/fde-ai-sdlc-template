---
name: domain-modeling
description: Load when modelling business concepts or rules - naming entities, starting a new feature area, deciding where business logic lives, or when one word means different things in different places. DDD subdomains, contexts, aggregates.
---
# Domain modeling

Generic practice from *Learning Domain-Driven Design*, *Building Microservices* and *Monolith to Microservices*.
This decides what the software means. Where its parts live is `component-boundaries`; how a class is shaped is
`code-design`.

## Classify the subdomains first (LDDD ch. 1, 11)
- **Core:** what makes this product different. Complex, changes often, worth your best design effort; build it.
- **Supporting:** needed, specific to you, but no advantage; keep it simple (CRUD is fine).
- **Generic:** solved problems everyone has (auth, payments, email, search); buy or adopt, don't build.
- Record the classification in `spec.md`. It drives effort, buy-versus-build (`architecture-decisions`) and which
  parts deserve the richer patterns below. Subdomains move between types over time; revisit when strategy shifts.

## Speak one language (LDDD ch. 2; Art of Agile Development ch. 12)
- Keep a glossary (`docs/glossary.md`): each business term, its meaning, and the term to avoid. Use those words in
  code, tests, specs and UI. If the code says `Account` where the business says `Customer`, fix one of them.
- Ask for concrete scenarios ("what happens when a paid order is cancelled after shipping?"). Rules hide in edge
  cases, not in nouns.
- When the language gets fuzzy or a term needs a qualifier, the model has a boundary there.

## Draw bounded contexts (LDDD ch. 3, 4)
- A bounded context is the area where one model and its language stay consistent. The same word may mean different
  things in two contexts ("product" in catalog vs shipping); that is fine as long as each context owns its meaning.
- Don't force one enterprise-wide model. Size a context to one consistent language and, ideally, one owner.
- Integrate contexts deliberately and name the relationship: shared kernel (a small shared model, changed together),
  customer-supplier, conformist (adopt the other's model as is), **anticorruption layer** (translate a foreign or
  legacy model at the edge, so it can't leak in), open-host service (a published, stable interface), or separate
  ways. Keep a context map in `docs/` once there are three or more contexts.

## Pick the business-logic pattern by complexity (LDDD ch. 5-7, 10)
- **Transaction script:** simple procedural steps in one transaction. Fine for supporting subdomains.
- **Active record:** simple logic over data structures that map closely to tables.
- **Domain model:** complex rules in the core. Use aggregates, value objects and domain events.
- **Event-sourced domain model:** when the history itself matters (audit, analysis, temporal queries). Costly;
  needs a reason (`architecture-decisions`).
- Start simple and move up when the rules outgrow the pattern (LDDD ch. 11 shows each migration).

## Aggregates (LDDD ch. 6; BM ch. 2)
- An aggregate is a consistency boundary: one root, invariants checked inside, changed in one transaction.
- Reference other aggregates by id, not by object. Keep aggregates small: if two must always change together,
  question the boundary before reaching for a distributed transaction (`distributed-workflows`).
- Model values (money, quantities, date ranges) as immutable value objects with their rules inside.

## Output
In `spec.md`: the subdomain list with types, new glossary terms, and the contexts touched. A new bounded context or
a change in how two contexts integrate is architecturally significant: write an ADR.

## Sources
*Learning Domain-Driven Design* (Khononov, 2021): ch. 1 (subdomain types), ch. 2 (ubiquitous language), ch. 3
(bounded contexts), ch. 4 (integration patterns, context map), ch. 5 (transaction script, active record), ch. 6
(domain model, aggregates, value objects), ch. 7 (event sourcing), ch. 10 (design heuristics, decision tree),
ch. 11 (evolving design decisions). *Building Microservices* 2nd ed. (Newman, 2021): ch. 2 (just enough DDD,
aggregates, bounded contexts). *Monolith to Microservices* (Newman, 2019): ch. 1 (aggregates and bounded contexts
as service boundaries). *The Art of Agile Development* 2nd ed. (Shore, 2021): ch. 12 (ubiquitous language).
