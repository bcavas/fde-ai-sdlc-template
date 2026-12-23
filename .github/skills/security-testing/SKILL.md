---
name: security-testing
description: Load before writing tests for authentication, authorization, access to another user's or tenant's data, input validation, file handling, or any security control. Negative and fault-injection tests that prove the control holds, instead of coverage for its own sake.
---
# Security testing

A test is a snapshot of what its author believed at the time (SCE ch. 4). Happy-path tests confirm the belief;
security tests try to break it. General test quality is in `test-design`; this skill decides which security cases
to write. Tests that block a merge automatically are a guard, which beats a checklist (SCE ch. 7).

## What to test first
Spend the effort where the critical functions are (`security-assumptions`), not evenly everywhere. For each entry
point that touches one, write:

**Authentication**
- No credential, a malformed one, an expired one, one signed with the wrong key, one for the wrong audience or
  issuer: each is rejected with the same generic error.
- Logout and revocation really end access.

**Authorization (OWASP A01, the most common failure)**
- User A asks for user B's record by id: refused. Repeat for every verb (read, update, delete, export).
- Tenant A asks for tenant B's data: refused, including through search, list and bulk endpoints.
- A normal user calls an admin action: refused.
- Fields the client must not set (role, owner, price, status) are ignored or rejected.

**Input**
- Oversized, empty, wrong type, wrong encoding, unexpected fields, path traversal (`../`), injection strings in
  each field that reaches a query, a shell, a template or a log.
- For parsers of untrusted formats (uploads, imports, webhooks), add a fuzz or property-based test if the stack has
  a tool for it.

**Fail closed**
- Make the auth provider, permission store or secret store unavailable in the test: the request is refused, not
  allowed.
- An exception inside a permission check results in "deny".

## Fault injection while you build (SCE ch. 4)
When you add a component, write tests for how it behaves when what it depends on goes wrong: the database drops and
reconnects, a dependency times out, a response is malformed or huge. Write them while the concern is fresh, during
development, not after the first incident.

## Avoid test theater (SCE ch. 4)
- A new guard needs a test that feeds it the real bad case, through the real build or pipeline, and sees it fail.
  Until then you don't know that it can.
- Coverage numbers are not evidence of security. One integration test that sends a real request with another
  tenant's token proves more than ten unit tests of a helper.
- Prefer tests that exercise the real middleware, routing and data layer, so a missing decorator or a misordered
  filter is caught.
- Assert on the outcome that matters: status code, no data in the body, nothing written, an audit log entry.

## Feed tests from reality (SCE ch. 4 and 8)
- Every security incident, near miss, review finding or experiment result becomes a regression test (`/lesson`).
- When the design changes, re-check that the assumptions the tests encode still hold.

## Test data
Use synthetic data. Never put real customer data, tokens or keys in fixtures (`AGENTS.md`, customer data rule).
Generate test credentials at test time.

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 2 (mental models, why evidence beats
belief), ch. 4 (fault injection during development, integration tests over unit tests, test theater, tests as
outdated mental models, test automation), ch. 7 (automatic guards over guidelines), ch. 8 (using past incidents as
a source of tests and experiments). OWASP Top 10:2025, A01 Broken Access Control.
