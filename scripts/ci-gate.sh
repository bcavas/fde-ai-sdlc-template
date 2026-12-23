#!/usr/bin/env bash
# Decides whether a pull request needs the Gate 4 checks, and runs scripts/gate-check.sh if it does.
# Run by .github/workflows/verify.yml, with the pull request's branch checked out. No AI credits.
# Reads HEAD_REF, BASE_REF, DRAFT (true/false), TITLE and AUTHOR from the environment.
#   work/* branches                      checked
#   the cloud agent's pull requests      checked (a copilot/ branch, or any branch when the author is Copilot), except:
#     into a work/* branch               not yet: that branch is checked on its own way to main
#     titled "chore: skip-sdlc <reason>" not checked, with a warning for the approver to judge
#   anything else                        not checked, with a warning
set -uo pipefail
cd "$(dirname "$0")/.."
: "${HEAD_REF:?}" "${BASE_REF:?}"
DRAFT="${DRAFT:-false}" TITLE="${TITLE:-}" AUTHOR="${AUTHOR:-}"

check() {
  if [ "$DRAFT" = "true" ]; then exec scripts/gate-check.sh "" "origin/$BASE_REF"; fi
  exec scripts/gate-check.sh --ready "" "origin/$BASE_REF"
}
skip() { echo "$1"; echo "CI-GATE: SKIPPED"; exit 0; }

[[ "$HEAD_REF" == work/* ]] && check
if [[ "$HEAD_REF" == copilot/* || "$AUTHOR" == *[Cc]opilot* ]]; then
  [[ "$BASE_REF" == work/* ]] && skip "Gate 4 runs when $BASE_REF goes to main."
  [[ "$TITLE" == "chore: skip-sdlc "?* ]] && skip "::warning::Gate 4 checks skipped because of the title. Approve only if this change is small enough to need no plan."
  check
fi
skip "::warning::Gate 4 checks did not run: they cover work/NNNN-slug branches and the cloud agent. Use a work/ branch for anything beyond a small change."
