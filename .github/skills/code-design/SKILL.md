---
name: code-design
description: Design rules for modules, classes, interfaces and dependencies - information hiding, cohesion and coupling, single responsibility, boundaries with third-party code, simple design. Use when planning a change, adding or splitting a module or class, or designing an interface.
---
# Code design: modules, classes and interfaces

Generic practice from *Code Complete* (2nd ed.) and *Clean Code*. The project's architecture notes in `AGENTS.md`
and `spec.md` win over anything here. Use this skill while writing `plan.md` and whenever a change adds or reshapes
a module, class or public interface.

## The primary imperative: manage complexity (CC ch. 5)
Design so that nobody has to understand the whole system to change one part. Two levers: keep essential
complexity in small, separately understandable pieces, and stop accidental complexity from growing.

## Heuristics
1. **Hide secrets.** For each module, ask "what should the rest of the system not need to know?" Hide data
   formats, algorithms, storage, external services and anything likely to change behind a stable interface
   (CC 5.3, information hiding).
2. **Identify what is likely to change** (business rules, external APIs, data formats, platform details) and
   isolate each behind its own module so a change stays local (CC 5.3; Clean Code ch. 10, "Organizing for change").
3. **One reason to change per module or class** (single responsibility). If you describe it with "and", or
   different people would ask for changes to different parts of it, split it (Clean Code ch. 10).
4. **High cohesion, low coupling.** Everything in a class serves its central purpose; collaborators are few and
   use small, explicit interfaces. Prefer passing what a function needs over handing it a whole object graph.
5. **A class interface presents one consistent abstraction** at one level. It is complete enough that callers
   don't reach into its data, and it exposes as little as possible: private by default, no public mutable fields
   (CC ch. 6).
6. **Objects vs data structures.** Objects hide data and expose behaviour; data structures expose data and have no
   behaviour. Don't make hybrids. Don't navigate through chains of other objects' internals
   (`a.getB().getC().doThing()`); ask the nearest collaborator instead (Law of Demeter, Clean Code ch. 6).
7. **Composition over inheritance.** Use inheritance only for a true "is a" relationship where any subclass can
   stand in for the base (Liskov). Keep hierarchies shallow (CC 6.3).
8. **Wrap third-party code at the boundary.** Put an adapter of your own between your code and an external library
   or API, so the rest of the code depends on your interface. Write small "learning tests" that pin the library
   behaviour you rely on, so an upgrade that changes it fails fast (Clean Code ch. 8).
9. **Separate construction from use.** Build objects and wire dependencies in one place (main, a factory, or
   dependency injection), so business code doesn't create its own collaborators (Clean Code ch. 11).
10. **Simple design, in priority order** (Clean Code ch. 12): passes all the tests, has no duplication, expresses
    the intent clearly, and uses as few classes and functions as the other three allow. Don't add layers or
    abstractions for needs you don't have yet.

## How to design (CC ch. 5)
- Design is iterative. Sketch at least two decompositions and pick the better one; record the rejected one in
  `plan.md` under "Not doing".
- Work both top-down (from the responsibilities) and bottom-up (from the objects you know you need).
- Prototype the risky or unfamiliar part with throwaway code that answers one question, then delete it.
- Drive the design until the implementation looks obvious. If it doesn't, the plan isn't ready.
- Prefer standard, well-known patterns and techniques over clever or exotic ones.

## Design review questions (use at Gate 3)
- What does each new module hide, and could its interface stay the same if that secret changed?
- Which parts are most likely to change, and is each isolated?
- Does any class have more than one reason to change?
- Can each part be tested without the others?
- Is every part strictly necessary for this work item?

## Sources
Code Complete 2nd ed.: ch. 5 (design in construction), 6 (working classes), 34 (themes). Clean Code: ch. 6 (objects
and data structures), 8 (boundaries), 10 (classes), 11 (systems), 12 (emergence), 17 (heuristics G7, G13, G14,
G17, G18, G36).
