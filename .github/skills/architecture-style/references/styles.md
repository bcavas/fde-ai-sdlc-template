# Architecture styles at a glance

Summarised in our own words from *Fundamentals of Software Architecture* (Richards and Ford, 2020), ch. 10-18.
Strength and weakness are relative; check them against your top three characteristics, not in the abstract.

| Style | Shape | Good at | Weak at | Fits when |
|---|---|---|---|---|
| Layered (ch. 10) | One deployable, technical layers | Simplicity, low cost, familiarity | Agility, scale, fault isolation; changes touch every layer | Small apps, tight budget, early start (keep it modular) |
| Modular monolith (ch. 8, 18) | One deployable, domain modules | Simplicity, cost, keeping changes local | Independent scaling and fault isolation | Default for one developer; one set of characteristics |
| Pipeline (ch. 11) | Filters joined by one-way pipes | Simple, composable transformations | Scale and fault tolerance of a single deployable | ETL, build and data processing jobs |
| Microkernel (ch. 12) | Core plus plug-ins via contracts | Customisation, extensibility, cost | Scale; the core becomes a bottleneck | Products with per-customer or per-platform variants |
| Service-based (ch. 13) | A handful of coarse domain services, often one shared DB | Pragmatic split, decent agility and fault isolation | Fine-grained scale; shared DB coupling | First step when a monolith must split |
| Event-driven (ch. 14) | Async processors reacting to events (broker or mediator) | Responsiveness, scale, extensibility | Testability, error handling, workflow visibility, consistency | High-throughput, reactive or highly concurrent workflows |
| Space-based (ch. 15) | Processing units with replicated in-memory data | Extreme, spiky elasticity | Cost, complexity, data consistency | Very high bursty load (ticketing, auctions) |
| Orchestration SOA (ch. 16) | Central orchestration engine | Enterprise-wide reuse (in theory) | Agility, testability, deployability; reuse creates coupling | Rarely today; mostly legacy |
| Microservices (ch. 17) | Many small services, each owning its data | Independent deploy and scale, fault isolation | Cost, performance (network hops), operational complexity, transactions | Several teams, clearly bounded domains, mature automation |

Decision reminders (ch. 18): one set of characteristics suggests one quantum; data placement comes before
communication style; synchronous by default, asynchronous when necessary; record the choice as an ADR.
