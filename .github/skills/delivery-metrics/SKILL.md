---
name: delivery-metrics
description: Load when measuring or reporting delivery performance for an engagement - deployment frequency, lead time for changes, change failure rate, time to restore service - or when someone asks whether the team is getting faster or safer.
---
# Delivery metrics

Generic practice, in our own words, drawn from *Software Architecture Metrics* (see Sources).

## The four measures (SAM ch. 1)
- **Deployment frequency:** how often a change reaches production. Count runs of `.github/workflows/release.yml`
  that passed the `production` environment.
- **Lead time for changes:** from first commit on a work item branch to running in production. Use the pull
  request's first commit date and the release that shipped it.
- **Change failure rate:** the share of production releases that needed a rollback, hotfix or incident. Link
  each incident note (`docs/templates/incident.md`) to the release that caused it.
- **Time to restore service:** from an incident starting to service restored, from the incident notes.

## Using them well
- Measure from data the repository and Actions already hold (pull requests, workflow runs, incident notes), so
  nobody keeps a spreadsheet by hand. A script that prints the four numbers for a date range is enough.
- Report them per engagement at each stage change and in the retro, with the trend, not as a target. Used as a
  target, any metric gets gamed.
- Read them together: speed without stability, or stability without speed, is not improvement.
- Gate 5 adds the security team's review time to lead time. Show it as its own segment so it is discussed with
  the security team on evidence, not anecdote.

## Practice check
Metrics show how fast work moves, not whether the gates were real. In the retro, and once partway through an
engagement longer than about a month, compare practice with `docs/WORKFLOW.md`:
1. Run `scripts/practice-check.sh <owner/repo> [since]`. It lists merged pull requests with time to merge, human
   approvals and missing `review.md` files, and counts recorded lessons.
2. Read the "Metrics" and "Deviations" sections of the merged plans, and ask the team what they worked around.
3. Write `docs/engagement/practice-review-<date>.md`: what matched, what didn't, and one change for each gap. Prefer
   a check over a reminder. A pull request merged minutes after opening is a question to ask, not a verdict.

## Watch for
- Comparing teams or engagements with different contexts as if the numbers were a league table.
- Counting deploys to non-production environments.
- Lead time that starts at merge, which hides review and planning time.

## Sources
*Software Architecture Metrics* (Ciceri, Farley, Ford, Harmel-Law, Keeling, Lilienthal, Rosa, von Zitzewitz,
Weiss and Woods, 2022): ch. 1 (the four key metrics and how architecture affects them).
