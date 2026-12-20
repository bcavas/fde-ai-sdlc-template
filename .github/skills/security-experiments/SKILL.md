---
name: security-experiments
description: Load when hardening a system for production, planning a game day, or asked to prove that a security control (authentication, alerting, secret detection, isolation, a scanner) still works when something goes wrong. Design a security chaos experiment with a hypothesis, scope and rollback.
---
# Security chaos experiments

A threat model and a decision tree are beliefs. An experiment injects an adverse condition and shows what the system
really does (SCE ch. 2 and 8). Use this in the harden stage and before a major release; the results go into the
security handoff the enterprise security team reviews at Gate 5. Never run an experiment against an environment
the working agreement doesn't allow, and never against production without the customer's written agreement.

## Pick the experiment
Good sources, in order (SCE ch. 8):
1. Past incidents and near misses, here or at the customer (`docs/lessons.md`).
2. Unmitigated or uncertain branches of the attacker decision tree (`security-assumptions`).
3. Assumptions in `spec.md` marked "experiment later".
If you already know a control is missing, don't experiment: fix it.

## Write the hypothesis
"If <adverse condition>, then <the system responds with expected behaviour>, because <control>." For example: "If a
deploy token from last quarter is used, the pipeline rejects it and an alert reaches the on-call channel within five
minutes."

## Write the spec
Copy `docs/templates/security-experiment.md` into the work item folder. Keep it as light as the risk allows; a
small experiment in a test environment needs only a few fields. The essentials:
- Source (incident, decision tree branch, assumption), system and scope (which environment, which services).
- Steady state: what normal looks like, measured.
- Hypothesis, the exact steps, and what evidence you will collect (logs, alerts, timings, responses).
- Stakeholders, including the people who run the service. No surprise experiments on someone else's system.
- Stop conditions and the rollback, tested before you start.

## Run it
- Start outside production: you still learn a lot (SCE ch. 8). Prove the experiment works on a toy setup first, then
  a real non-production system with a willing team.
- Collect exactly the evidence the spec names. Then compare what happened with the hypothesis.

## Examples to adapt (SCE ch. 3 and 8)
- A misconfigured or over-privileged role is introduced: is it blocked or detected?
- A credential is committed in code, configuration or a script: how far does it travel through the pipeline before
  `secret-scan` or a person catches it, and how fast is it rotated?
- An expired or unapproved credential is used to push or deploy: rejected? alerted?
- The vulnerability scanner or secret scanner is unavailable: do merges block or pass silently?
- A non-critical component is switched off during load (the airlock): do critical functions keep running?
- A request carries another tenant's token: refused and logged?

## After the experiment
- Write short release notes: hypothesis, result, what surprised you, actions with owners. Most readers need only the
  summary.
- Turn each confirmed gap into a work item (`/intent`) and each finding into a regression test
  (`security-testing`) or a lesson (`/lesson`). Rerun the experiment after the fix.
- Once an experiment is trusted, automate it so it runs on a schedule. Evidence goes stale as the system changes.
- Review surprises without blame. Ask what made the outcome reasonable to the people involved at the time, not who
  slipped (SCE ch. 6).
- Summarise the results in the threat model section of the next release's security handoff (`/release-gate`).

## Game days
If the team or customer isn't ready for automated experiments, run a game day: walk through the scenario together,
by hand, in a test environment. It is also practice for incident response, which makes the real thing calmer (SCE
ch. 6 and 8).

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 2 (resilience stress testing, the
experimentation tier, fail-safe versus safe-to-fail), ch. 3 (experiments that expose coupling; the IAM experiment
with misconfigured roles), ch. 6 (practising response, blameless review, neutral questions), ch. 8 (lessons from
early adopters, hypotheses, experiment design specifications, collecting and analysing evidence, release notes,
automating experiments, game days, experiments for build pipelines).
