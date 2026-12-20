# Security experiment: <short name>

Author: <name>. Date: <YYYY-MM-DD>. Work item: <docs/work/NNNN-slug>. Skill: `security-experiments`.
Use only the fields the experiment needs; a small test-environment experiment can skip the optional ones.

## Source
<Past incident, near miss, decision tree branch in spec.md, or an assumption marked "experiment later".>

## System and scope
<Service or component. Environment (dev, test, staging; production only with the customer's written agreement).
What is in and out of bounds.>

## Steady state
<What normal looks like, with the measurement: request success rate, alert volume, login latency.>

## Hypothesis
If <adverse condition>, then <expected response>, because <control>.

## Steps
1. <exact action that injects the condition>
2. <...>

## Evidence to collect
<Logs, alerts, timings, responses, who noticed and when.>

## Stakeholders (optional)
<People who run the service and agreed to the experiment; customer contacts if their systems are involved.>

## Stop conditions and rollback
<When to stop early, and the exact steps to restore the steady state. Test the rollback before starting.>

## Result
<Filled after the run: what happened, compared with the hypothesis. What surprised you.>

## Actions
- <action> - owner - work item or test that tracks it

## Release note
<Two or three sentences for the security handoff and stakeholders.>
