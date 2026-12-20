---
name: kickoff
description: Start an engagement in a new repository created from this template. Fill the engagement charter and working agreement with the team, then apply the repository settings.
argument-hint: "[customer name and one line on the engagement]"
disable-model-invocation: true
---
# Engagement kickoff

Input: the text after the command.

1. Check that `docs/engagement/charter.md` does not exist yet. If it does, the engagement has started; stop and
   say so.
2. Ask the engagement lead, a few questions at a time, until each is concrete: the customer's problem and
   desired outcome, who the customer's technical owner and executive sponsor are, the target handover date,
   where the system will run after handover, the customer's compliance and data-residency rules, and what data
   the team may see.
3. Write `docs/engagement/charter.md` from `docs/templates/charter.md` and `docs/engagement/working-agreement.md`
   from `docs/templates/working-agreement.md`. Use the `working-agreements` skill for the RACI table and
   interaction modes, and `security-design` for the compliance section.
4. Fill the "Engagement" section of `AGENTS.md` with the names from the charter.
5. List what the engagement lead must do by hand, in this order, and do not do it yourself:
   fill `.sdlc/config.env`, edit `.github/CODEOWNERS`, run `scripts/apply-settings.sh <owner/repo>`, and run
   `scripts/test-guardrails.sh` and `scripts/verify.sh`.
6. Open a pull request with the charter and working agreement. The customer's technical owner and the
   engagement lead both review it; this is Gate 0.
7. Suggest `/intent` for the first discovery work item and the `customer-discovery` skill for the interviews.
