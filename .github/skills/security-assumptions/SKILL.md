---
name: security-assumptions
description: Load when specifying or changing a feature that touches a critical function (money, identity, customer data, availability) or adds an entry point, or when asked how something could be attacked or abused. Map critical functions, write down safety assumptions and an attacker decision tree.
---
# Security assumptions and attacker decision trees

Every builder carries a mental model of how the system behaves, and it is always incomplete. Attackers win by
finding the "this will always be true" assumptions in it (SCE ch. 2). This skill is the cheap first pass: write the
model down so a reviewer, a test or an experiment can challenge it. It complements the STRIDE pass in
`security-design`: STRIDE lists threat types per boundary; this finds the assumptions and the attacker's cheapest
path. Record the result in the "Security assumptions" section of `spec.md`.

## 1. Name the critical functions (SCE ch. 2 and 4)
- List what the system must keep doing for the customer, in their words: "take payments", "show a clinician the
  right patient record". Two to five items.
- For each feature in the spec, say which critical function it supports, or "none".
- **Airlock:** decide what can be switched off during an incident and still leave the critical functions running
  (reports, recommendations, exports). Build it so it really can be switched off on its own, with a flag or a
  separate deployable (`release-safety`). A compromised non-critical part should be cheap to cut loose.

## 2. Map the flows
Sketch, in a few lines or a diagram, how data moves for each critical function: entry point, services, stores,
third parties, and the identities (human and machine) at each hop. Mark trust boundaries. Hidden flows, such as
DNS, a shared cache or a forgotten admin path, are where surprises come from.

## 3. Write the safety assumptions (SCE ch. 2)
For each flow, write the conditions it relies on and what happens when one stops holding. Useful prompts:
- What must be true for this to stay safe? ("only the owning tenant can read this bucket", "tokens expire in 15
  minutes", "the upstream validates the amount")
- Which single change would make the system unsafe? Removing authentication from a storage bucket is one; changing
  the file format inside it is not. Those changes need a check that fails if someone makes them.
- What if a dependency is slow, missing or returns something odd?
Each assumption gets one of: a test (`security-testing`), an automatic guard (`pipeline-security` or a fitness
function), an experiment later (`security-experiments`), or "accepted, because ...".

## 4. Draw the attacker's decision tree (SCE ch. 2)
Attackers have budgets and want a return, so they take the cheapest path to their goal first.
1. Root: the attacker's goal against a critical function. Most attacks are for money (steal data to sell,
   extortion); a few are espionage.
2. Branches: the ways to get there, starting with the cheapest. Think in stages: initial access, staying in
   (persistence), reaching more (expansion), then the goal itself. A leaked credential or a misconfiguration is
   usually cheaper than an exploit.
3. At each node, write the mitigation you have now, or "none".
4. Work on the cheap, unmitigated branches first. Skip exotic attacks until the easy ones are closed.
A nested list in `spec.md` is enough. If you already know a branch is unprotected, fix it rather than test it.

## 5. Keep it alive
- Re-read the tree when the design changes, after an incident (add what really happened), and before Gate 5. The
  release's handoff summarises it in the threat model section (`/release-gate`).
- Draft it with the people who know the system, including the customer's engineers. Several heads find more
  loopholes than one.

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 2 (mental models and how attackers
exploit them; the evaluation tier: mapping flows to critical functionality, documenting assumptions about safety
boundaries, attacker math, decision trees, the feedback flywheel), ch. 3 (designing identity and access as
interactions), ch. 4 (the airlock approach to critical functionality, challenging "always true" assumptions while
anticipating scale).
