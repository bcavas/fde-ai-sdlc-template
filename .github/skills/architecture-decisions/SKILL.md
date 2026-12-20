---
name: architecture-decisions
description: Test whether a choice is architecturally significant and record it as an ADR in docs/adr/. Use when choosing a framework, datastore, protocol, style or boundary, or before reversing an earlier design choice.
---
# Architecture decisions

Generic practice from *Fundamentals of Software Architecture*, *Learning Systems Thinking* and *Software
Architecture: The Hard Parts*. ADRs live in
`docs/adr/NNNN-slug.md`, written from `docs/templates/adr.md`. Read existing ADRs before proposing a change that
touches what they cover.

## Is it significant? (FSA ch. 19)
Write an ADR when the choice affects any of: **structure** (style, partitioning, who owns data), **architecture
characteristics** (it moves performance, security, availability...), **dependencies** between components or on
outside services, **interfaces and contracts** (APIs, events, versioning), or **construction techniques**
(frameworks, languages, build and deploy approach). A library swap that changes none of those is a technical
choice; note it in `plan.md` instead.

## Analyse the trade-off before deciding (HP ch. 1, 15)
There is rarely a best practice for a hard architecture choice, only trade-offs in your context.
1. **Find what is entangled:** which parts and forces does the choice couple together (data, workflow,
   deployability, team)?
2. **List options MECE:** mutually exclusive, collectively exhaustive, at the same level of detail. Don't compare
   a product with a pattern.
3. **Build a trade-off table:** options as columns, the characteristics that matter here as rows, a plain
   advantage or disadvantage per cell. Qualitative is fine when numbers would be invented.
4. **Avoid the out-of-context trap:** weigh only the rows that matter for this system; ten small wins don't beat
   one deal-breaker. Walk two or three real scenarios from the domain through each option.
5. **Give the bottom line:** one sentence a non-specialist can act on, then the evidence. Distrust any option whose
   advocates name no downside.

### Build, buy or adopt? (TSP ch. 8; LDDD ch. 1)
For a library, service or vendor: is the capability core to the product (build) or generic (buy or adopt)? Check
total cost (licences, hosting, the time to integrate and upgrade), maintenance health and community, licence fit,
data and exit (how hard is it to leave?), and security posture. Put the check in the ADR's Context.

## Write it well (FSA ch. 19; LST ch. 7)
1. **Context:** the forces that make a decision necessary now, and the realistic options. Two or three options
   is normal; one option means you have not looked.
2. **Decision:** state it plainly and actively: "We will use a single Postgres database owned by the orders
   module." Not "Postgres seems a good fit".
3. **Reasons:** why matters more than how. Give the three to five reasons that convinced you, each one
   understandable, relevant to the context, and checkable later. Someone who reverses the decision without the
   why will re-learn its lesson the hard way.
4. **Consequences:** what gets better, what gets worse, what it costs, what it rules out. Every decision has a
   downside; if you can't name one, look harder. Name the trade-off against the top characteristics.
5. **Pitfalls and disagreements:** the strongest argument against, and what would make you revisit.
6. **Compliance:** how the decision will be kept: a fitness function, a lint rule, a review check. A decision
   with no enforcement decays (see `fitness-functions`).

## Lifecycle (FSA ch. 19)
- Status is `Proposed`, `Accepted` or `Superseded by NNNN`. Never edit the decision of an accepted ADR; write a
  new one that supersedes it and update the old one's status line. History is the point.
- Every ADR names a **decision owner** (accountable for the call) and a **reviewer** who is not the author. The
  reviewer approves the ADR's pull request; the author never accepts their own ADR.
- If the decision binds the customer after handover (a datastore they must run, a vendor they must pay, a public
  API), the customer's technical owner is a reviewer too, and the ADR says so.
- Leave a 24-hour pause before accepting one that is costly to reverse (new datastore, new deployable, public
  API), so the reviewer reads it fresh (LST ch. 5).

## Anti-patterns (FSA ch. 19)
- **Covering your assets:** putting off a decision for fear of being wrong. Decide at the last responsible moment,
  then commit.
- **Groundhog day:** the same debate recurs because nobody recorded why. Point to the ADR.
- **Decisions in chat:** a decision that lives in a conversation or commit message is lost. Link the ADR from
  `spec.md` or `plan.md` instead.

## Sources
*Fundamentals of Software Architecture* (Richards and Ford, 2020): ch. 2 (trade-offs, "why is more important than
how"), ch. 19 (architecture decision anti-patterns, architectural significance, ADR structure, status and
superseding). *Learning Systems Thinking* (Montalion, 2024): ch. 5 (responding rather than reacting), ch. 7 (building a
proposition: reasons, strengthening them, honest pitfalls). *Software Architecture: The Hard Parts* (Ford, Richards,
Sadalage and Dehghani, 2021): ch. 1 (no best practices, ADRs, trade-offs), ch. 15 (build your own trade-off
analysis: entangled dimensions, MECE lists, the out-of-context trap, domain cases, bottom line over evidence).
*Technology Strategy Patterns* (Hewitt, 2018): ch. 8 (build/buy/partner, due diligence). *Learning Domain-Driven
Design* (Khononov, 2021): ch. 1 (generic subdomains are bought or adopted).
