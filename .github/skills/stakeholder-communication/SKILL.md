---
name: stakeholder-communication
description: Load when writing for customer stakeholders or executives - a status update, executive summary, decision request, one-page proposal, steering-committee deck, trade-off explanation or architecture diagram for a non-engineering audience.
---
# Stakeholder communication

Generic practice, in our own words, drawn from *The Software Architect Elevator*, *Communication Patterns* and
*Technology Strategy Patterns* (see Sources).

## Start from the reader (SAE ch. 18-19; CP ch. 1)
- Name the reader and the one thing you need from them: know, decide, approve or act. Write that first.
- Executives decide between options under constraints; they do not need the mechanism. Translate technical
  facts into what they change: cost, risk, time, the customer's own customers.
- Pick the altitude and stay there. Mixing board-level framing with configuration detail loses both audiences.

## The 30-second answer (SAE ch. 20)
- Every update opens with the answer: status, the decision needed, and the date it is needed by. Someone who
  reads one paragraph should be able to act.
- Then the evidence, then the detail, in that order. Put detail in an appendix or a link.

## Formats that work
- **Status update (weekly):** overall status in one word with a reason; done since last time; next; risks and
  issues with an owner and a date; decisions needed. Keep a RAID log (risks, assumptions, issues, decisions) in
  `docs/engagement/raid.md` and update it in the same change.
- **One-slider or one-pager (TSP ch. 7):** the problem, the recommendation, the two or three options considered,
  the cost and the ask. If it does not fit on one page, the thinking is not finished.
- **Decision request (TSP ch. 8-9):** the decision, the options with their trade-offs in the reader's terms, a
  recommendation, what happens if no decision is made, and the deadline. Link the ADR for engineers.

## Explaining trade-offs (SAE ch. 21)
- Show options as a choice between what each buys and what it costs, never as right versus wrong. A trade-off
  with no downside is not credible.
- Use numbers and ranges, not adjectives: "adds about two weeks", "cuts the monthly bill by about a third".
- Say what you are unsure of and how you will find out.

## Diagrams for the audience (CP ch. 7, 9)
- One message per diagram. Title it with the message ("Orders no longer wait for the warehouse system"), not the
  topic ("Architecture").
- Executives get context-level views (people, systems, flows of value); engineers get container and component
  views. Keep a legend, consistent shapes and colours, and no unexplained acronyms.
- Keep diagram sources as text in the repository (for example Mermaid) so they change with the code.

## Watch for
- Bad news held back until the steering committee. Raise a risk the week you see it.
- Green status with red risks underneath.
- Engineering vocabulary in executive material.

## Sources
*The Software Architect Elevator* (Hohpe, 2020): ch. 18-21 (explaining technical topics to executives, the
architect elevator, writing for busy readers, emphasising the decision). *Communication Patterns* (Read, 2023):
ch. 1 (knowing your audience), ch. 7 and 9 (diagram patterns and anti-patterns). *Technology Strategy Patterns*
(Hewitt, 2018): ch. 7-9 (communicating strategy, one-slider, presenting recommendations).
