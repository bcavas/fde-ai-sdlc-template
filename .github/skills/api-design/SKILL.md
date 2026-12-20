---
name: api-design
description: Load before designing, adding or changing an API that other code calls - HTTP/REST endpoints, RPC or gRPC, GraphQL, webhooks or a public library interface. Style, spec-first, errors, pagination, idempotency, versioning, breaking changes.
---
# API design and evolution

Generic practice from *Mastering API Architecture*, *Continuous API Management*, *RESTful Web API Patterns and
Practices Cookbook* and *Building Microservices*. For event and message contracts use `event-design`; for the
code behind the interface use `code-design`. The project's ADRs win over anything here.

## Choose the style on purpose (CAM ch. 6; MAA ch. 1)
- **Resource (REST):** the default for public and cross-team HTTP APIs: nouns, standard methods, cacheable reads.
- **RPC (gRPC, JSON-RPC):** internal, high-traffic, tightly versioned service-to-service calls.
- **Query (GraphQL):** many clients that each need a different slice of a rich graph.
- **Event:** consumers that react to facts rather than ask for them (see `event-design`).
- An interface is a language its consumers have to learn: pick one style per API and stay consistent. A choice of
  style for a public API is architecturally significant: write an ADR (`architecture-decisions`).

## Design it before building it (MAA ch. 1; Microservices Up and Running ch. 3)
1. Start from the consumer's job: which actions and queries does the caller need? Not from your tables.
2. Write the contract first (OpenAPI, protobuf, GraphQL schema) and commit it. Review the contract, then build.
   Generate stubs, mocks and validation from it, so the spec cannot drift from the code.
3. Use the consumer's vocabulary. Names leak: internal table and class names in a public API become permanent.

## Shape the details (MAA ch. 1; RWAPC ch. 3)
- **Collections:** always paginate (cursor-based for large or changing sets), with a documented maximum page size.
  Offer filtering and sorting through explicit parameters.
- **Errors:** one error format everywhere (for HTTP, the problem-details shape is a good default): a stable machine
  code, a human message, and the field that failed. Use status codes for their meaning: 4xx is the caller's fault,
  5xx is yours. Never leak stack traces or internal ids.
- **Writes:** make them safe to repeat. `PUT` and `DELETE` are idempotent by definition; for `POST` accept an
  idempotency key (`distributed-resilience`). Design reversible actions where the business allows (cancel, undo).
- **Messages:** extensible by default. Clients must ignore fields they don't know; servers must not require fields
  that old clients can't send.
- **Hide implementation:** don't expose database ids, internal enums or the shape of your storage.

## Change without breaking anyone (BM ch. 5; CAM ch. 5, 7; MAA ch. 1)
- **Additive changes are safe:** new optional fields, new endpoints, new enum values only if clients were told to
  tolerate unknown values. Removing, renaming, retyping or making a field required is breaking.
- **Tolerant reader:** consume only the fields you need, so a provider's additive change can't break you.
- **Semantic versioning** on the contract. For a breaking change prefer, in order: don't make it; expand then
  contract (add the new form, migrate consumers, then remove the old); run old and new versions side by side
  for a published period. Lockstep deploys of provider and consumers are the last resort.
- **Detect breakage mechanically:** diff the committed spec in CI and fail on a breaking change without a major
  version bump; back it with contract tests (`test-design`).
- **Retire on purpose:** announce deprecation with a date, track who still calls the old version, then remove it.
  An API nobody can retire becomes a permanent cost.

## Output
In `spec.md`: the contract file path, the style chosen and why, the versioning rule, and how breaking changes are
caught. Link an ADR for a new public API.

## Sources
*Mastering API Architecture* (Gough, Bryant and Auburn, 2022): ch. 1 (REST, RPC and GraphQL, collections and
pagination, error handling, OpenAPI, versioning, choosing an exchange format). *Continuous API Management* 2nd ed.
(Medjaoui et al., 2021): ch. 5 (changing an API, improving changeability), ch. 6 (the five API styles), ch. 7 (API
product lifecycle, retirement). *RESTful Web API Patterns and Practices Cookbook* (Amundsen, 2022): ch. 3 (recipes
3.6 idempotent actions, 3.8 repeatable and 3.9 reversible actions, 3.10 extensible messages, 3.11 modifiable
interfaces). *Building Microservices* 2nd ed. (Newman, 2021): ch. 5 (handling change, expansion changes, tolerant
reader, catching breaking changes, coexisting versions). *Microservices Up and Running* (Mitra and Nadareishvili,
2021): ch. 3 (deriving actions and queries from jobs to be done, spec-first).
