---
name: incremental-migration
description: Load when replacing, rewriting, porting or splitting existing code, a legacy system or a database - including moving off a framework or vendor. Strangler fig, branch by abstraction, parallel run, data-migration order, small reversible steps.
---
# Incremental migration

Generic practice from *Monolith to Microservices*, *Building Microservices*, *Software Architecture: The Hard Parts*
and *Mastering API Architecture*. For improving code structure without changing behaviour at small scale use
`refactoring`; this skill is for replacing a whole part of a system while it keeps running.

## Have a goal first (MtM ch. 2; BM ch. 3)
- Write down what the migration should achieve and how you'll measure it (faster deploys, lower cost, removing an
  unsupported dependency). "Modernise" is not a goal. If a cheaper change reaches the goal, do that instead.
- The existing system is rarely the enemy: it works and encodes years of rules. Splitting too early, before the
  domain is understood, creates a distributed monolith (`domain-modeling`).
- Classify each step as reversible or irreversible. Move fast on reversible steps; slow down and write an ADR for
  irreversible ones.

## Never big-bang (MtM ch. 2, 3)
- Migrate one slice at a time, each slice in production before the next starts. A rewrite that ships only at the
  end ships late, if at all.
- Pick the first slice for learning: valuable enough to matter, loosely coupled enough to be easy.

## Patterns (MtM ch. 3; MAA ch. 8)
- **Strangler fig:** put a proxy or routing layer in front of the old system; send one route at a time to the new
  implementation; retire the old code path when traffic is gone.
- **Branch by abstraction:** inside one codebase, introduce an interface over the part to replace, switch callers to
  it, build the new implementation behind it, flip over (with a flag, see `release-safety`), delete the old one.
- **Parallel run:** call both old and new, return the old result, compare and log differences until they agree.
  The safest proof for rewrites of calculations and rules.
- **Decorating collaborator:** add new behaviour by intercepting calls to the old system, without changing it.
- **Change data capture:** react to the old system's data changes when you can't change its code.
- **Anticorruption layer:** translate the old model at the edge so it doesn't leak into the new one.

## Data last, carefully (MtM ch. 4; HP ch. 6)
- Data is the hard part. Decide whether to split the code first (easier, keeps a shared database for a while) or
  the data first (more risk up front, fewer surprises later). Code first is the usual default.
- Shared-database coping patterns while you move: a database view as a read contract, a wrapping service that owns
  access, then transfer ownership of the tables to the new component.
- Synchronise on write and keep reading from the old store until the new one is proven; then switch reads; then
  stop writing to the old one (expand-contract at system scale).
- Expect to replace joins and foreign keys with calls or copies, and transactions with sagas
  (`distributed-workflows`). Count those costs before you split.

## Check progress (MtM ch. 2)
Set checkpoints with numbers (traffic moved, defects, lead time) and be willing to stop. Sunk cost is not a reason
to continue.

## Sources
*Monolith to Microservices* (Newman, 2019): ch. 2 (understanding the goal, reversible and irreversible decisions,
incremental migration, checkpoints, sunk cost), ch. 3 (strangler fig, branch by abstraction, parallel run,
decorating collaborator, change data capture), ch. 4 (decomposing the database, views, wrapping services,
synchronising data, split code or data first, sagas). *Building Microservices* 2nd ed. (Newman, 2021): ch. 3
(have a goal, the monolith is rarely the enemy, premature decomposition). *Software Architecture: The Hard Parts*
(Ford, Richards, Sadalage and Dehghani, 2021): ch. 4 (is the codebase decomposable?), ch. 6 (decomposing monolithic
data). *Mastering API Architecture* (Gough, Bryant and Auburn, 2022): ch. 8 (strangler fig, facade and adapter).
