---
name: component-boundaries
description: "Draw and check top-level component, package or service boundaries: what each owns, granularity, coupling, dependency direction, cycles. Use when deciding where a capability lives or reviewing cross-module dependencies."
---
# Component boundaries

Generic practice from *Fundamentals of Software Architecture*, *Foundations of Scalable Systems*, *Learning
Systems Thinking* and *Software Architecture: The Hard Parts*. This is the level above classes: packages, modules, deployables. For classes and interfaces
inside a component use `code-design`. The project's `docs/adr/` and `AGENTS.md` win over anything here.

## Identify components (FSA ch. 8)
Work the loop and expect several passes:
1. Propose initial components from the main workflows or the actors and their actions, not from the data tables.
2. Assign each requirement to one component. A requirement that needs three components is a hint.
3. Check each component's responsibilities still read as one coherent purpose.
4. Check each against the architecture characteristics: parts with different scale, availability or security
   needs probably belong in different components, maybe different quanta.
5. Restructure and repeat.

Avoid the **entity trap**: one "manager" component per database table (`OrderManager`, `CustomerManager`) is a
CRUD layer, not an architecture. Components should do work in the domain, not wrap rows.

## Granularity (FSA ch. 8, 13, 17; FSS ch. 9)
- Too coarse: unrelated changes collide, the component has many reasons to change.
- Too fine: one change ripples through several components, or they must chat constantly to finish one task.
- Split for a reason you can name: different characteristics, different change rate, a clear bounded context,
  security isolation, or a different data owner. Merge when two parts always change together or need a
  transaction across them.

### Forces that push apart and pull together (HP ch. 7)
List both before deciding, and let the stronger side win:
- **Split (disintegrators):** unrelated responsibilities, very different change rates, different scale or
  throughput, fault isolation, different security needs, an extension point that changes often.
- **Join (integrators):** steps that need one database transaction, a workflow that would need constant
  coordination, shared code that changes with both, data so related that splitting forces joins over the network.

### Sharing code between components (HP ch. 8; BEA ch. 5)
- Options, roughly from least to most coupled at runtime: **copy** the code (fine for small, stable snippets),
  a **shared library** (versioned; each consumer upgrades when it chooses), a **shared service** (one deploy, but
  every caller now depends on its uptime and latency), a **sidecar** for cross-cutting operational concerns
  (logging, auth, TLS).
- Reuse pays off when the shared part is abstract and changes rarely. Sharing volatile domain code couples every
  consumer to its change rate; prefer duplication over the wrong abstraction across components.

### Who owns the data (HP ch. 9)
- Each table or collection has exactly one owning component that writes it. When two want to write, resolve it:
  split the table, give one a data domain both read, delegate writes to one owner who exposes an API, or merge the
  two components. Record the owner in `spec.md`.

## Coupling (FSA ch. 3)
- **Cohesion:** everything in a component serves its purpose. Grouping by "they share utilities" is the weakest kind.
- **Connascence:** two parts are connascent if changing one forces a change in the other. Static forms (names,
  types, meaning of values, argument order, shared algorithm) are visible in code; dynamic forms (order of
  execution, timing, shared values, identity) only show at runtime and are worse.
  - Prefer weaker forms: replace shared magic values and positional conventions with named, typed contracts.
  - The further apart two parts are, the weaker their connascence must be. Strong coupling is fine inside a
    component and costly across components, and worst across a network.
- **Dependency direction:** depend toward stable, abstract parts. Volatile code should depend on stable code,
  never the reverse. No cycles between components: a cycle means none of them can be changed, tested or reused
  alone. Guard this with a fitness function (`fitness-functions`).

## Relationships produce effect (LST ch. 2, 9)
A system's behaviour comes from how parts interact, not from the parts alone. When drawing a boundary, look at
what crosses it: which information flows, which events, which decisions. A boundary that splits a busy flow of
information is in the wrong place, however tidy the boxes look.

## Output
In `spec.md` Design or `plan.md`: a short list of components, one line each on what it owns (behaviour and data)
and what it depends on. New top-level components, or a change in who owns data, are architecturally significant:
write an ADR.

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 3 (modularity, cohesion, coupling,
abstractness and instability, connascence), ch. 7 (quanta), ch. 8 (component identification, granularity, entity
trap), ch. 13 and 17 (service granularity). *Foundations of Scalable Systems* (Gorton, 2022): ch. 9 (principles of
microservices). *Learning Systems Thinking* (Montalion, 2024): ch. 2 (relationships produce effect), ch. 9 (patterns
in the technology system). *Software Architecture: The Hard Parts* (Ford, Richards, Sadalage and Dehghani, 2021):
ch. 7 (granularity disintegrators and integrators), ch. 8 (reuse patterns), ch. 9 (data ownership). *Building
Evolutionary Architectures* 2nd ed. (Ford, Parsons, Kua and Sadalage, 2022): ch. 5 (effective reuse = abstraction +
low volatility, sidecars).
