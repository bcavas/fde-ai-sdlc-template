---
name: handover-gate
description: Prepare the handover gate at the end of an engagement. Check the handover checklist, the runbooks and the repository transfer plan, and list what is still open.
argument-hint: "[target handover date]"
disable-model-invocation: true
---
# Handover gate

Input: the target date after the command.

1. Load the `handover` skill.
2. Create `docs/engagement/handover.md` from `docs/templates/handover-checklist.md` if it does not exist.
3. For each item, find the evidence in the repository (runbook path, dashboard link in `docs/`, training record,
   the ADRs the customer must know) and tick it only when the evidence exists. Put the path next to the tick.
4. Check the repository transfer section: the customer's organization name, who on their side accepts the
   transfer, which secrets, environments and Copilot settings must be recreated on their side (a transfer moves
   code, issues and pull requests, but not organization-level settings), and the credential rotation list.
5. Write what is still open, with an owner and a date, at the top of the file.
6. Commit `handover: checklist update` and open a pull request. The handover gate passes when the customer's
   technical owner and the engagement lead both approve it.
7. Suggest the `productize-learnings` and `delivery-metrics` skills for the engagement retro.
