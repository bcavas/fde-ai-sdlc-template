---
name: intent
description: Start a new work item. Clarify an idea, bug or incident, write docs/work/NNNN-slug/intent.md from the template, and open a GitHub issue for it.
argument-hint: "[short description of the idea, bug or incident]"
disable-model-invocation: true
---
# Capture intent

Input: the text after the command.

1. Act as an analyst. Ask, a few questions at a time, until each is concrete: what can't be done today, who is
   affected (on the customer's side and ours), what better looks like, constraints, what is out of scope, and how
   success will be checked. If the input is a bug or incident, also ask for evidence (error, logs, steps to
   reproduce). Use `customer-discovery` when the answers have to come from the customer's people, and
   `domain-modeling` when terms are ambiguous. If the problem has happened before, use `systems-thinking`.
2. Do not propose solutions yet beyond what is needed to clarify the outcome.
3. Pick the next number: the highest `NNNN-` prefix in `docs/work/` plus one (start at 0001). Choose a short
   kebab-case slug.
4. Create branch `work/NNNN-slug` from `main` if the working tree is clean; otherwise say so and stop.
5. Write `docs/work/NNNN-slug/intent.md` from `docs/templates/intent.md`. Fill "Author" with the engineer's name.
   Leave the Gate section unticked.
6. Open a GitHub issue from the "Work item" issue form titled `NNNN: <title>`, linking the intent file, and put
   its number in the intent's "Issue" line. If you cannot create issues, give the engineer the text to paste.
7. Commit `intent(NNNN): <title>`, push the branch and open a draft pull request.
8. Gate 1 is decided by the engagement lead and a customer stakeholder, not by the author. Tell the engineer who
   must review it, and stop. When they accept, they fill the Decision and "Approved by" lines.
