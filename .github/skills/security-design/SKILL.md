---
name: security-design
description: Load before designing or changing authentication, authorization, secrets, personal or payment data handling, file uploads, or any endpoint or integration exposed to users or the internet. Threat model, least privilege.
---
# Security by design

Generic practice from *Building Microservices*, *Mastering API Architecture* and *Continuous API Management*.
This skill is for design and build time. Before a release, also run Copilot CLI's built-in `/security-review` on the diff; the enterprise security team's
review (Gate 5) comes after, not instead.
Input validation and error messages are in `error-handling`. Related security skills: `security-assumptions`
(critical functions, assumptions, attacker decision trees), `secure-coding` (writing the code),
`dependency-safety`, `security-testing`, `pipeline-security` and `security-experiments` (proving controls work).

## Threat-model the change (MAA ch. 6)
A short pass for any change that adds an entry point, a trust boundary or sensitive data. Record it in `spec.md`.
1. **Objective:** what are you protecting (data, money, availability, reputation)?
2. **Decompose:** sketch the data flow; mark every trust boundary (browser to server, service to third party, user
   input to database).
3. **Find threats with STRIDE** at each boundary: Spoofing identity, Tampering with data, Repudiation (no audit
   trail), Information disclosure, Denial of service, Elevation of privilege.
4. **Rate** each by impact and likelihood (`architecture-risk`), mitigate the high ones, accept the rest on purpose.
5. **Validate:** each mitigation has a test or check. A new guard needs a test that feeds it the real bad case, through the real build or pipeline, and sees it fail.
Then do the `security-assumptions` pass for the critical functions the change touches: STRIDE finds threat types,
the decision tree finds the attacker's cheapest path.
For public HTTP APIs, also walk the OWASP API Security Top 10 (broken object-level authorization is the most
common: always check the caller may access *this* record, not just this endpoint).

## Principles (BM ch. 11)
- **Least privilege:** every user, service, token and database account gets only the access it needs, for as short
  a time as practical.
- **Defense in depth:** don't rely on one control. Validate at the edge and in the service; authenticate at the
  gateway and authorize in the service.
- **Zero trust over implicit trust:** being inside the network is not a credential. Authenticate service-to-service
  calls.
- **Automate it:** security checks that run in `scripts/verify.sh` or CI beat checklists.
- **Prefer controls that don't depend on people (SCE ch. 7):** remove the hazard, then substitute a safer method,
  then an automatic guard, then a warning; a guideline or training is the last resort, not the plan.

## Authentication and authorization (MAA ch. 7; BM ch. 11)
- Don't build your own identity system or crypto; use the platform's or a standard (OAuth 2 and OpenID Connect for
  users, client credentials or mTLS between services). Treat auth as a generic subdomain (`domain-modeling`).
- Keep user identity and machine identity apart: don't share API keys between users or services.
- Authorize on the server for every request, per resource. Beware the **confused deputy**: a service acting on a
  user's behalf must carry and check the user's rights, not use its own broader ones.
- Validate tokens fully (signature, issuer, audience, expiry). Keep tokens short-lived; scope them narrowly.
- **Identity granularity (SCE ch. 3):** two components sharing one identity both get the union of its permissions;
  give each service its own. Too fine, though, and operators can't follow it. Pick the level a newcomer could audit.
- **Access that expires (SCE ch. 3):** grant elevated human access for a limited time, approved by a peer, rather
  than permanently. Remove accounts nobody uses; abandoned admin accounts are common.
- Prefer making authentication part of the architecture (at the gateway or edge, one standard token) over each
  service implementing its own (SCE ch. 3).

## Secrets and credentials (BM ch. 11)
- Never in code, config committed to git, logs or error messages. Load from environment or a secrets manager. The
  repository's secret-scan hook is a backstop, not the plan.
- Plan rotation from day one: if a credential leaks, how fast can you replace it? Prefer short-lived credentials.

## Data protection (BM ch. 11)
- Encrypt in transit (TLS everywhere, including internal calls) and at rest for sensitive data; use the platform's
  key management.
- Collect and keep only the personal data you need; know where each piece lives and how to delete it.
- Back up what you can't lose, and **test restoring** it. An untested backup is a hope.

## Customer compliance and data residency
- At the start of the engagement, record the customer's rules in `docs/engagement/working-agreement.md`: which
  regulations apply, where data may be stored and processed (regions, countries, clouds), which data the team
  may see, and whether production data may leave the customer's environment at all.
- Default to the strictest reading until the customer confirms otherwise in writing. Never copy production data
  into a dev, test or agent environment without that written confirmation; use synthetic or masked data.
- Keep customer secrets in the customer's secret store, never in this organization's. At handover the customer
  rotates every credential the team used (`handover`).
- Every release goes to the enterprise security team with `docs/templates/security-handoff.md` filled in.

## Dependencies and patching (BM ch. 11; BEA ch. 4)
- Choosing, adding and triaging dependencies is in `dependency-safety`. In short: pin dependency versions, run a vulnerability scan for the stack (for example `npm audit`, `pip-audit`, `osv-scanner`)
  as part of verification, and patch on a schedule, not only after incidents.
- Prefer few, well-maintained dependencies; check the license fits (`fitness-functions`).

## Sources
*Building Microservices* 2nd ed. (Newman, 2021): ch. 11 (least privilege, defense in depth, automation, the five
functions of cybersecurity, credentials, patching, backups, zero trust, data in transit and at rest, service-to-
service and human authentication, the confused deputy, JWTs). *Mastering API Architecture* (Gough, Bryant and
Auburn, 2022): ch. 6 (threat modeling, STRIDE, OWASP), ch. 7 (OAuth2, OIDC, scopes, authorization enforcement,
not mixing keys and users). *Continuous API Management* 2nd ed. (Medjaoui et al., 2021): ch. 4 (security pillar).
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 3 (identity and access as designed
interactions, identity granularity, time-based peer-reviewed access, authentication as architecture), ch. 7
(hierarchy of security solutions). *Building Evolutionary Architectures* 2nd ed. (Ford, Parsons, Kua and Sadalage, 2022): ch. 4 (legality of
open-source libraries as a fitness function).
