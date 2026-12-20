---
name: productize-learnings
description: Load at an engagement retro, or when the same custom work has been built for more than one customer - deciding whether one-off work should become a reusable component, template or product feature, and how to hand it to the product team.
---
# Productize learnings

Generic practice, in our own words, drawn from *Software Architecture: The Hard Parts*, *Building Evolutionary
Architectures* and *Continuous API Management* (see Sources). Forward deployed work is where the product learns
what customers really need; this skill is how that learning gets back.

## Spot the candidates
- At each retro, list what the team built that was not specific to this customer: connectors, deployment scripts,
  data mappings, admin tools, skills and evals in this template.
- Look across engagements, not only this one. Built once is a one-off; built twice is a pattern; the third
  customer should get a reusable asset.

## Decide whether to reuse (SAHP ch. 8)
- Reuse has a cost: coupling between everyone who uses it, a release process, an owner, documentation. Choose the
  lightest form that works: copy and adapt (a documented pattern), a shared library, a shared service, or a
  product feature.
- Prefer copying while the thing is still changing quickly; share it once it is stable. Sharing something
  volatile couples every user to every change.
- If it becomes a shared service or library, it needs a named owning team and a versioning policy before anyone
  else depends on it.

## Hand it over (CAM ch. 3)
- Write it up for the product team as a decision request (`stakeholder-communication`): the customer problem, how
  many engagements hit it, what was built, and what making it reusable would cost.
- If it becomes an API or component others call, treat it as a product: a clear contract, documentation,
  versioning and deprecation rules (`api-design`).
- Remove customer names, data and secrets before anything leaves the engagement repository. Check the contract
  allows the reuse.

## Keep this template improving (BEA ch. 5)
- Lessons about the way of working (gates, hooks, skills, evals) go back into this template through a pull
  request to the template repository in your enterprise organization, with the eval that proves the change.
- Add a fitness function when a rule should hold in every future engagement.

## Sources
*Software Architecture: The Hard Parts* (Ford, Richards, Sadalage and Dehghani, 2021): ch. 8 (reuse patterns:
code replication, shared library, shared service, sidecars). *Building Evolutionary Architectures* 2nd ed.
(Ford, Parsons, Kua and Sadalage, 2022): ch. 5 (evolutionary architecture topologies and fitness functions).
*Continuous API Management* 2nd ed. (Medjaoui, Wilde, Mitra and Amundsen, 2021): ch. 3 (API as a product).
