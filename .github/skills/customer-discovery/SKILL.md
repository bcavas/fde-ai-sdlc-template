---
name: customer-discovery
description: Load when learning a customer's problem or domain - planning or running interviews with domain experts, writing up requirements from the customer, building a glossary, or running an event-storming or story-mapping session. Not for modelling code (use domain-modeling).
---
# Customer discovery

Generic practice, in our own words, drawn from *Learning Domain-Driven Design*, *Microservices: Up and Running* and
*The Art of Agile Development* (see Sources). Use it in the discovery stage of an engagement and in `/intent`
whenever the answers have to come from the customer's people. The engagement's own rules in `AGENTS.md` and
`docs/engagement/working-agreement.md` win over anything here.

## Before the first session
- Find the people who do the work, not only the people who asked for the project. A sponsor knows the goal; the
  operators know the exceptions. Aim for both in the first week.
- Write down what you think the problem is, in one paragraph, before talking to anyone. Compare it after each
  session; the gaps are what you did not know you were assuming.
- Agree with the customer's technical owner what data and systems the team may look at. Record it in the
  working agreement before you open anything.

## Running interviews (LDDD ch. 2; MUR ch. 3)
- Ask about the last real occurrence ("walk me through the last time a claim was rejected"), not the general
  case. Real stories carry the exceptions, workarounds and handoffs that a general description smooths over.
- Ask what happens before and after the step they own, who they hand work to, and what they do when the system
  is down. Integration and failure needs surface here.
- Capture their words exactly. When two people use the same word differently, or different words for the same
  thing, note it; that is a boundary between contexts, not a mistake to correct.
- End each session by reading back the three most important things you heard and asking what you got wrong.

## Shared glossary (LDDD ch. 2)
- Keep `docs/engagement/glossary.md`: term, meaning in the customer's words, where it is used, and the term in
  code if it differs. Add terms the day you hear them.
- Use the glossary's terms in specs, code, tests and status updates. A translation layer between the business's
  language and the code's is a source of bugs (`domain-modeling`).

## Event storming (LDDD ch. 12)
- For a process with several roles or systems, run a session with domain experts and engineers together: lay out
  domain events in time order (past tense, "Order shipped"), then add the commands that cause them, the actors,
  the systems involved, and the policies ("whenever X, then Y").
- Mark hot spots (disagreements, unknowns, pain) as you go and do not resolve them in the room. Each hot spot
  becomes an open question in an intent or a follow-up interview.
- Photograph or transcribe the result into the work item folder the same day.

## From findings to work items (AAD ch. 8)
- Write each need as a job story or a short user story with a concrete example, not as a feature. Keep stories
  small enough to deliver in days; split by workflow step or by business rule, not by technical layer.
- Every story names who on the customer's side can say whether it is done. If nobody can, it is not ready.
- Feed accepted stories into `/intent`. Keep rejected and parked ideas in the discovery notes with the reason.

## Watch for
- Building the sponsor's solution instead of the operators' problem.
- A glossary that only engineers read.
- Discovery that never ends: set a time box with the engagement lead and decide with what you know.

## Sources
*Learning Domain-Driven Design* (Khononov, 2021): ch. 2 (discovering domain knowledge, ubiquitous language),
ch. 12 (event storming). *Microservices: Up and Running* (Mitra and Nadareishvili, 2020): ch. 3 (understanding
the domain before designing). *The Art of Agile Development* 2nd ed. (Shore, 2021): ch. 8 (stories, customer
examples, planning).
