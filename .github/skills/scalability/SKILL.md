---
name: scalability
description: "Plan for growth in load or data: find the bottleneck, then scale by replication or optimisation with stateless services, caching, queues, autoscaling and cost in view. Use when a spec has load targets or a component saturates."
---
# Scalability

Generic practice from *Foundations of Scalable Systems* and *Fundamentals of Software Architecture*. For making
one piece of code faster use `performance-tuning`; this skill is about system capacity.

## Two levers, one rule (FSS ch. 1)
You add capacity by **replication** (more copies of the busy resource) or **optimisation** (do more with what
you have: better queries, indexes, algorithms). Either way, **find the real bottleneck first.** Replicating a
part that isn't saturated adds cost and no capacity. Measure under realistic load before and after.

## The usual path, in order (FSS ch. 2, 5)
Take each step only when measurements say the previous one is exhausted. Most small systems never pass step 2.
1. **One server, one database,** with sensible indexes and no N+1 query patterns.
2. **Scale up** the database or server; often the cheapest step, until throughput stops improving for the money.
3. **Stateless services behind a load balancer.** Keep session and conversational state out of the service
   (in the client, a token, or a shared store) so any instance can serve any request and failed instances are
   simply skipped. Sticky sessions make balancing and failover harder; avoid them.
4. **Cache reads** (see below) to take load off the database.
5. **Read replicas** for read-heavy load, accepting that replicas lag (`distributed-data`).
6. **Queue slow work** so the user-facing request returns quickly and workers absorb bursts at their own pace.
7. **Partition data** (sharding) only when one database can't hold the writes; pick the partition key so load
   spreads evenly and common queries hit one partition.

## Caching (FSS ch. 6)
- Cache-aside is the common pattern: read the cache, on a miss read the source and populate the cache.
- Every cache needs an answer to "when is this stale, and how stale is acceptable?" Set a time-to-live, invalidate
  on write where correctness matters, and never cache per-user data under a shared key.
- Use HTTP caching (`Cache-Control`, `ETag`, conditional requests) for anything served over the web; it is free
  capacity provided by browsers and CDNs.
- Watch the hit rate. A cache with a low hit rate is cost and complexity with no benefit.

## Elasticity and cost (FSS ch. 5, 8; FSA ch. 4)
- Autoscaling and serverless trade capacity for money. Set upper limits and budget alerts; a traffic spike or a
  retry storm should not become an unbounded bill.
- Tune autoscaling parameters by measurement: the defaults are rarely the best balance of latency and cost.
- Elasticity (handling sudden bursts) is a different characteristic from scalability (handling steady growth).
  Name which one the spec needs.

## Operate it (FSS ch. 16)
You can't scale what you can't see. Before scaling work, make sure request rate, error rate, latency percentiles
and resource saturation are observable per component, and that deploys are automated so adding capacity is a
config change, not a project.

## Sources
*Foundations of Scalable Systems* (Gorton, 2022): ch. 1 (replication and optimisation, scalability trade-offs and
costs), ch. 2 (scaling a basic architecture step by step), ch. 5 (stateless services, load balancing, health
checks, elasticity, session affinity), ch. 6 (application and web caching), ch. 8 (serverless, autoscaling and
cost), ch. 10 (scaling relational databases: scale up, read replicas, partitioning), ch. 16 (automation,
observability). *Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 4 (elasticity versus
scalability).
