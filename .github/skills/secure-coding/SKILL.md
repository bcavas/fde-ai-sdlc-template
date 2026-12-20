---
name: secure-coding
description: Load before writing or editing code that handles requests, user input, database queries, files or paths, sessions, tokens, cryptography, serialization, shell commands or error responses. Construction-time rules so the code an agent writes is secure by default.
---
# Secure coding

Security is something the running system does, not a property it has once (SCE ch. 1). Most of it is ordinary
engineering quality applied at trust boundaries (SCE ch. 4). This skill covers how to write the code.
Threat modelling and auth design are in `security-design`; validating input and shaping errors in general are in
`error-handling`; dependencies are in `dependency-safety`; tests for these rules are in `security-testing`.

## Assume your own output is suspect
Code from an assistant, including this one, often contains the same mistakes a hurried human makes: outdated
crypto, missing error handling, a leaked secret, an invented API (OpenSSF guide). Before you finish:
- Re-read every line that crosses a trust boundary and name the check that guards it.
- Confirm every library, function and flag you used exists in the version the project pins. Look it up; don't
  recall it.
- State in the pull request what you were unsure of. The human reviewer at Gate 4 owns the result.

## Choose boring, standard building blocks (SCE ch. 4)
- Never write your own authentication, session handling, CSRF protection, password hashing, crypto or input
  sanitiser. Use the framework's middleware or the platform's service. Doing it yourself only makes sense when it
  is the product the customer is paying for.
- Use the pattern the codebase already uses for the same job. Two ways of doing auth or SQL in one service gives
  you the weaknesses of both, and an attacker only needs the weaker one.
- Prefer well-understood technology over new and exciting technology. New tools are less understood by you and
  more interesting to attackers. If the project has an approved-libraries list in `AGENTS.md`, use it; anything
  outside it is a question for the engineer, not a decision for you.
- For new components, use a memory-safe language unless an ADR says otherwise. Code that has to cross into C or
  C++ gets extra review and, where possible, a sandbox around the risky part, such as a format parser.

## Rules at every trust boundary (OWASP Top 10:2025)
- **Access control (A01):** authorize on the server, per request and per record: "may this caller act on *this*
  object?" Deny by default. Never trust an id, role or price sent by the client.
- **Injection (A05):** parameterised queries or the ORM's bound parameters, never string-built SQL, shell or LDAP.
  Call processes with an argument list, never through a shell with interpolated input. Encode output for its
  context (HTML, attribute, URL, JavaScript) using the template engine's escaping.
- **Server-side requests (A01):** when the server fetches a URL that a user supplied, allow-list the hosts and
  schemes, and block internal and metadata addresses.
- **Files and paths:** resolve the path, then check that it is still inside the allowed folder. Never use an
  uploaded file's name as a path. Check the size and type before reading the whole file.
- **Deserialization (A08):** never unpickle, unmarshal or `eval` untrusted data. Parse into a schema-validated type.
- **Crypto (A04):** use the platform's vetted library with its defaults. No MD5 or SHA-1 for security, no ECB, no
  home-made tokens. Use the secure random generator for tokens and ids that must not be guessed.
- **Configuration (A02):** secure defaults in code: debug off, verbose errors off, CORS closed, cookies `Secure`,
  `HttpOnly` and `SameSite`, security headers on. Never read a secret from source code; read it from the
  environment or the secret store.
- **Exceptional conditions (A10):** a failed security check fails closed. A caught exception in auth, payment or
  permission code never falls through to "allow".

## Error messages near a security boundary (SCE ch. 4)
- Away from a boundary, explicit error messages help users fix their own mistakes and shorten diagnosis. Be clear.
- At a boundary (login, password reset, token check, lookup by id), say less: no hint about whether the account
  exists or how close the guess was.
- When the user can't act on the detail, return a short message with a correlation id and log the detail
  server-side (`observability`). Never show a stack trace to an end user.

## Challenge "this is always true" (SCE ch. 2 and 4)
Attackers look for the assumptions builders never question. Before writing a handler, write down what you assume:
the caller is logged in, the upstream service is up, the file is small, the id belongs to this tenant. Then make
the code behave safely when each assumption is false, and note the assumption in a comment or in `spec.md`
(`security-assumptions`).

## Keep it simple enough to review (SCE ch. 3 and 4)
- One purpose per function on security paths. A reviewer should follow the data from input to storage without
  jumping through layers of abstraction.
- Use the type system to make unsafe states hard to express: separate types for raw and validated input, for
  user ids and tenant ids.
- Small diffs. A security change mixed into a large refactor will not get a real review.

## Hierarchy when you add a protection (SCE ch. 7)
Prefer, in order: remove the hazard (don't collect the data, don't expose the endpoint); swap in a less hazardous
method (managed service, safe API); add an automatic guard (a check that blocks the bad case in code or CI); add a
warning; and only last, a written guideline. A comment saying "remember to check X" is the weakest option.

## Sources
*Security Chaos Engineering* (Shortridge and Rinehart, O'Reilly 2023): ch. 1 (security as a verb), ch. 2 (mental
models and the assumptions attackers exploit), ch. 3 (linearity, isolation, choosing boring technology), ch. 4
(boring technology, not building your own middleware, standardised raw materials and memory safety, error messages
and trace ids, anticipating that dependencies fail, typing, premature abstractions), ch. 7 (hierarchy of security
solutions). OWASP Top 10:2025 (owasp.org/Top10/2025), categories A01, A02, A04, A05, A08, A10. OpenSSF Best
Practices and AI/ML Working Groups, *Security-Focused Guide for AI Code Assistant Instructions* (2025,
best.openssf.org), on reviewing assistant output and verifying APIs and packages.
