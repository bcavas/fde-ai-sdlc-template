---
name: deployment-models
description: Load when deciding how a system is hosted for one or many customers - a dedicated stack per customer, a shared multi-tenant pool or a mix; customer isolation; scripted onboarding of a new customer; or what may differ between environments.
---
# Deployment models

Generic practice, in our own words, drawn from *Building Multi-Tenant SaaS Architectures* (see Sources). Record
the chosen model as an ADR (`architecture-decisions`) and its operational cost in the handover plan.

## The three models (BMTSA ch. 2-3)
- **Silo (dedicated):** each customer gets their own stack. Strongest isolation, simplest compliance story,
  easiest for the customer to take over at handover. Costs more per customer and multiplies operations.
- **Pool (shared):** customers share the same running stack, separated by a tenant identifier in every request
  and every row. Cheapest to run and to upgrade, hardest to isolate and to hand to one customer.
- **Bridge (mixed):** shared where it is safe (stateless services) and dedicated where it matters (data stores,
  noisy or regulated components).

## Choosing for an engagement
- One customer who will run the system themselves after handover: default to **silo** in the customer's own
  cloud account or subscription. Pooling across customers would block the handover.
- A product your organization will run for several customers: weigh pool or bridge, and check each customer's
  data-residency and isolation rules first (`security-design`).
- Write down what forces the choice: compliance, cost per customer, noisy neighbours, upgrade cadence, and who
  operates it after the team leaves.

## Isolation (BMTSA ch. 4)
- In a pool, every query, cache key, queue message, log line and metric carries the tenant identifier, taken from
  the authenticated context and never from user input.
- Enforce isolation below the application where the platform allows it (row-level security, per-tenant keys or
  schemas), and test it: a test that tries to read another tenant's data must fail (`fitness-functions`).
- Know your blast radius: which failure takes down one customer and which takes down all of them.

## Onboarding and environments
- Onboarding a new customer or environment is a script or pipeline, not a runbook of console clicks: create
  infrastructure, configure identity, seed reference data, register monitoring. If it is not scripted it will
  drift.
- Environments differ only in configuration (sizes, endpoints, secrets references, feature flags), never in code
  or build artifacts. List the differences in one place.
- Production in the customer's account is deployed by the release workflow after Gate 5 (`release-safety`).

## Watch for
- A pooled design chosen for cost that the customer cannot take over.
- Tenant context passed as a parameter that some code path forgets.
- Per-customer code branches. Use configuration and flags instead.

## Sources
*Building Multi-Tenant SaaS Architectures* (Golding, 2024): ch. 2 (multi-tenant architecture fundamentals and
deployment models), ch. 3 (silo, pool and bridge models), ch. 4 (onboarding, identity and tenant isolation).
