---
name: release-safety
description: Load before deploying, changing a database schema or data in production, adding a feature flag, or shipping a risky or user-visible change. Separate deploy from release, flags, canary, expand-contract migrations, a written rollback step.
---
# Release safety

Generic practice from *Building Microservices*, *The Art of Agile Development*, *Mastering API Architecture* and
*Building Evolutionary Architectures*. The repository's production-gate hook asks before deploy commands; this
skill decides how the change should go out so that asking is a formality.

## Small batches, always releasable (AoAD ch. 13, 15; BM ch. 7)
- Integrate to the main branch at least daily, behind flags if unfinished. Long-lived branches are deferred merge
  pain and deferred risk.
- The main branch must always pass `scripts/verify.sh` and be deployable. A red main is fixed before new work.
- One change per release where possible: when something breaks, you know what.

## Separate deploying from releasing (BM ch. 8; MAA ch. 5; AoAD ch. 15)
- **Deploy** puts code on servers; **release** exposes behaviour to users. Decouple them with a **feature flag**, so
  a deploy is boring and a release is a config change you can undo in seconds.
- Flags are debt: each gets an owner and a removal date written next to it (in `plan.md` or the flag's
  definition). Remove the flag and the dead branch once the release is done. Keep flag checks at one entry point,
  not scattered through the code.
- Never use a flag to hide untested code paths from tests: test both states.

## Roll out progressively (BM ch. 8; MAA ch. 5)
- **Canary:** send a small share of traffic (or internal users first) to the new version, compare error rate and
  latency (`observability`), then widen. Define the abort threshold before you start.
- **Blue-green:** run old and new side by side and switch traffic; switching back is the rollback.
- **Parallel run or traffic mirroring:** run the new path on real input without using its result, and compare.
  Best for rewrites (`incremental-migration`).
- Match the technique to the risk; a small engagement with one server can still flag and roll back.

## Database and data changes (BEA ch. 6; BM ch. 8)
- **Expand, then contract.** Step 1: add the new column or table, with code that writes both old and new. Step 2:
  backfill and switch reads. Step 3: once nothing reads the old shape, remove it in a later release. Each step is
  separately deployable and reversible.
- Never rename or drop in the same release that stops using it. Never make a migration that the previous
  application version can't run against: during a deploy, both versions are live.
- Version migrations in the repository and run them through the same pipeline as code. Back up before destructive
  steps and know how long a restore takes.

## Write the rollback step before you need it (EMS ch. 2; BM ch. 9)
- In `plan.md` (Risks) or the release checklist: how to undo this release, how long it takes, and what data a
  rollback could lose. If the honest answer is "we can't", that is the risk to mitigate first (expand-contract,
  a flag, or a backup).
- Prefer fast recovery over trying to prevent every failure: a quick, practised rollback beats a perfect release
  that nobody can reverse.

## Sources
*Building Microservices* 2nd ed. (Newman, 2021): ch. 7 (continuous integration, branching models), ch. 8 (zero-
downtime deployment, separating deployment from release, feature toggles, canary release, parallel run), ch. 9
(mean time to repair over mean time between failures). *The Art of Agile Development* 2nd ed. (Shore, 2021): ch. 13
(continuous integration), ch. 15 (feature flags, continuous deployment). *Mastering API Architecture* (Gough,
Bryant and Auburn, 2022): ch. 5 (separating deployment and release, canary, traffic mirroring, blue-green).
*Building Evolutionary Architectures* 2nd ed. (Ford, Parsons, Kua and Sadalage, 2022): ch. 6 (evolutionary database
design, evolving schemas). *Enabling Microservice Success* (Wells, 2024): ch. 2 (when a release goes wrong,
restoring service quickly).
