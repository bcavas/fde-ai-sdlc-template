# Working agreement: <customer> - <engagement name>

Date: <YYYY-MM-DD>. Reviewed at each stage change. Changed only by pull request.

## Decision rights (RACI)
R = does the work, A = accountable (one person), C = consulted, I = informed.

| Decision | Engagement lead | Engineers | Customer technical owner | Customer sponsor | Security team |
|---|---|---|---|---|---|
| Scope change | A | C | R | C | I |
| Architecture decision (ADR) | A | R | C | I | I |
| Gate 1 (intent) | A | R | C | I | |
| Production release (Gate 5) | A | R | C | I | C |
| Security sign-off | I | C | I | | A |
| Access to customer data | C | I | A | I | C |
| Handover date | R | C | A | C | I |

## Team interaction modes
| Customer team | Mode (collaboration / facilitating / as a service) | Until |
|---|---|---|
| | | |

## Cadence and channels
- Status update: <day>, written, to <names> (`stakeholder-communication`).
- Demo: <cadence>. Questions go to: <channel>. Expected answer time: <hours>.
- Escalation for blockers: <path>.

## Compliance and data
- Regulations that apply: <...>
- Where data may be stored and processed: <regions, countries, clouds>
- Data the team may see: <...>. Production data in dev, test or agent environments: <never | masked only | allowed, with written approval on date>
- Customer secrets live in: <the customer's secret store>

## AI tools
- Copilot surfaces in use: <CLI, VS Code, cloud agent, code review>
- The cloud agent may pick up issues: <yes / no>
- Copilot CLI local sandbox on engineers' machines: <required / not required, because ...> (`docs/COPILOT-FIT.md`)
- Customer restrictions on AI tools or models: <none | ...> (also recorded in `AGENTS.md`)
