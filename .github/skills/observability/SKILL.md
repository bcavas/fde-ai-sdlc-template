---
name: observability
description: Load before adding or changing logging, metrics, tracing, health checks or alerts, or when building anything that runs unattended (a service, worker, scheduled job). What to record, correlation ids, what never to log, alerting on symptoms.
---
# Observability

Generic practice from *Building Microservices*, *The Art of Agile Development*, *Designing Distributed Systems*
and *Enabling Microservice Success*. The goal: when something breaks at 3 a.m., the system tells you what and
where without a debugger. For reporting errors inside code use `error-handling`.

## Build for operation from the start (AoAD ch. 15)
- Treat operability as a feature with acceptance checks in `spec.md`: how will you know it works in production,
  how will you know it broke, and what will you do then?
- Every unattended process gets: structured logs, a few key metrics, a health check, and a written first response
  for each alert (a short runbook section in `docs/`).

## Logs (BM ch. 10)
- **Structured** (JSON or key-value), one event per line, with timestamp, level, service, and a **correlation id**
  created at the edge and passed on every downstream call and message. Without it, logs from several services
  can't be joined.
- Log events that matter for diagnosis: requests in and out at boundaries, state changes, decisions, failures with
  their context. Not every function call.
- Levels mean something: `error` needs a human, `warn` is unusual but handled, `info` is the story of normal
  operation, `debug` is off in production.
- **Never log** secrets, tokens, passwords, full card numbers or personal data you don't need. Redact at the logger,
  not at each call site (`security-design`).

## Metrics (BM ch. 10; MAA ch. 5)
- For each request path: rate, errors, and latency as percentiles (p50, p95, p99), never only averages.
- For each resource or queue: utilisation, saturation (queue depth, pool exhaustion) and errors.
- Plus one or two business metrics (orders placed, jobs completed) that show users are getting value.
- Watch label cardinality: per-user or per-request labels blow up metric storage.

## Traces (BM ch. 10)
- Once a request crosses more than one process, add distributed tracing (OpenTelemetry is the common standard)
  so you can see where the time went. Propagate trace context through queues as well as HTTP.

## Health checks (DDS ch. 4, 5)
- **Liveness:** the process is not stuck; restart it if this fails. Keep it cheap and dependency-free.
- **Readiness:** the instance can serve traffic now (dependencies reachable, warm-up done); stop routing to it if
  not. Don't let a down dependency fail liveness, or every instance restarts at once.

## Alerts (BM ch. 10; EMS ch. 2)
- Alert on **symptoms users feel** (error rate, latency, failed jobs, dead-letter queue growth) against a target
  such as an SLO, not on every cause (CPU at 80%). Causes go on dashboards.
- Each alert must be actionable and link to its runbook entry. An alert nobody acts on trains you to ignore alerts.
- Add **semantic monitoring**: a synthetic transaction that exercises a key user journey in production and alerts
  when it fails, even if every component looks healthy.

## Prove it
A test or local run shows the log line, metric or health response for the main path and one failure path. In
`plan.md`, name which alerts the change adds and where their runbook entries live.

## Sources
*Building Microservices* 2nd ed. (Newman, 2021): ch. 10 (observability vs monitoring, log aggregation, correlation
ids, metrics aggregation, cardinality, distributed tracing, alerting, semantic monitoring, testing in production).
*The Art of Agile Development* 2nd ed. (Shore, 2021): ch. 15 (Build for Operation). *Designing Distributed Systems*
(Burns, 2018): ch. 4 (adapters for monitoring, logging and health), ch. 5 (readiness probes). *Mastering API
Architecture* (Gough, Bryant and Auburn, 2022): ch. 5 (important metrics for APIs, reading the signals). *Enabling
Microservice Success* (Wells, 2024): ch. 2 (knowing when something important is broken, restoring service quickly).
