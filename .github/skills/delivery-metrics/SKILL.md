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

## Watch for
- Comparing teams or engagements with different contexts as if the numbers were a league table.
- Counting deploys to non-production environments.
- Lead time that starts at merge, which hides review and planning time.

## Sources
*Software Architecture Metrics* (Ciceri, Farley, Ford, Harmel-Law, Keeling, Lilienthal, Rosa, von Zitzewitz,
Weiss and Woods, 2022): ch. 1 (the four key metrics and how architecture affects them).
