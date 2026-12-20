---
name: systems-thinking
description: Look beneath a recurring bug, incident or design problem for the patterns, structures and assumptions causing it (iceberg model, seven questions) before fixing. Use when a problem keeps coming back or when framing an intent.
---
# Systems thinking

Generic practice from *Learning Systems Thinking*. Use it to frame problems in `intent.md`, to look past the
symptom in `/lesson`, and to sanity-check a design before it hardens into an ADR.

## Why linear fixes fail (LST ch. 1-2)
- A system's behaviour comes from the relationships between its parts, not from any part alone. Cause and effect
  are often separated in time and place.
- So the obvious fix is often counterintuitive in effect: it treats the symptom and strengthens the structure
  that caused it. Adding another check, retry or manual step can be that kind of fix.
- Software is sociotechnical. On an engagement, the way the team and the customer plan, review and decide is part of the system and shows up
  in the code.

## The iceberg (LST ch. 3)
For a problem that has happened more than once, write one line at each level, top to bottom:
1. **Event:** what happened, visibly? (the bug, the outage, the missed date)
2. **Pattern:** has it happened before? when, and under what conditions?
3. **Structure:** what in the code, tooling, process or schedule makes that pattern likely?
   (no test seam, a shared table, a deploy step done by hand, work always squeezed before a deadline)
4. **Mental model:** what belief keeps that structure in place? ("it's only a prototype", "the API never changes")
Interventions at the lower levels last; interventions at the event level have to be repeated. Look for the
leverage point: the smallest structural change that stops the pattern.

## Seven questions for patterns (LST ch. 9, 10)
When modelling a system or a problem area, ask:
1. How does information flow? Where is it created, stored, transformed? Is the flow observed?
2. What events happen, and what happens next after each?
3. What are the boundaries, why do they exist, and do they match the domain?
4. What are the building blocks, and how do they relate?
5. What is the delivery process? How are priorities, quality and "done" decided?
6. How are people organised? (Which team owns what, what is handed to Copilot, what is automated, and where does the customer's team take over?)
7. How is discourse structured? Where are decisions and their reasons recorded?
Sketch the answers as a quick diagram or list; the act of modelling matters more than the artefact (LST ch. 10).

## Conceptual integrity (LST ch. 2, 12)
A system has integrity when its concepts fit together and serve one purpose. Before adding a new concept (a new
term, a new kind of component, a second way of doing the same thing), check it fits the existing ones or say
explicitly that it replaces them. Keep one name per concept across spec, code and ADRs.

## Habits (LST ch. 2, 4, 5, 7)
- **Write to think.** Draft the problem statement before the solution; vague writing means vague thinking.
- **Ask "what if we do nothing?"** and follow that path honestly. It exposes blind spots and sometimes the answer.
- **Respond, don't react.** For a decision you feel strongly about, give it a pause and reread it later.
- **Give reasons.** A recommendation is a claim plus the reasons that support it plus its known weaknesses.

## Output
In `intent.md` or the incident note: the four iceberg lines and the proposed leverage point. In `/lesson`: if the
lesson repeats, name the structure, not just the event, and propose the structural change as a new intent.

## Sources
*Learning Systems Thinking* (Montalion, 2024): ch. 1 (linear versus nonlinear thinking), ch. 2 (conceptual
integrity, relationships produce effect, counterintuitiveness, writing as thinking), ch. 3 (iceberg model: events,
patterns, structure, mental models; leverage points), ch. 4 (blind spots, "what if we do nothing?"), ch. 5
(responding rather than reacting), ch. 7 (systemic reasoning, propositions), ch. 9 (pattern thinking, seven
questions), ch. 10 (modelling together), ch. 12 (successful systems solve root causes).
