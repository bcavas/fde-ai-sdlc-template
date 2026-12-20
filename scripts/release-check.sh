#!/usr/bin/env bash
# Gate 5 check: is the security handoff for a release complete, including the security team's decision?
# The enterprise security team approves outside GitHub; this checks that their decision was recorded.
# Usage: scripts/release-check.sh <version>
# Run by /release-gate while preparing (expect only the decision section to be missing) and by
# .github/workflows/release.yml inside the production job, where any failure stops the deploy. No AI credits.
set -uo pipefail
cd "$(dirname "$0")/.."
version="${1:-}"
[ -n "$version" ] || { echo "Usage: $0 <version>"; exit 2; }
f="docs/releases/$version/security-handoff.md"
fail=0
ok()  { echo "  OK    $1"; }
bad() { echo "  FAIL  $1"; fail=1; }

echo "Gate 5 checks for release $version"
if [ ! -f "$f" ]; then
  bad "$f missing (run /release-gate $version)"
  echo "RELEASE-CHECK: FAIL"; exit 1
fi

# Every section must have content other than the template's placeholder lines.
for section in "Changes in this release" "Threat model" "Data handled" "Dependencies" "Scan results" "Deploy and rollback"; do
  # Template placeholders are <...> (possibly over several lines) and empty table rows.
  body="$(awk -v h="## $section" '$0==h{on=1;next} /^## /{on=0} on' "$f" \
          | perl -0pe 's/<!--.*?-->//sg; s/<[^<>]*>//sg' \
          | grep -vE '^[[:space:]]*$|^[|[:space:]-]*$|^\| *Pull request *\|' || true)"
  if [ -n "$body" ]; then ok "$section filled"; else bad "$section is empty or still the template text"; fi
done

field() { sed -nE "s/^$1:[[:space:]]*(.*)$/\\1/p" "$f" | head -1 | xargs; }
ref="$(field 'Approval reference')"; who="$(field 'Security reviewer')"; when="$(field 'Decision date')"
if [ -n "$ref" ];  then ok "security approval reference: $ref"; else bad "no security team approval reference"; fi
if [ -n "$who" ];  then ok "security reviewer: $who"; else bad "no security reviewer named"; fi
if [[ "$when" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then ok "decision date: $when"; else bad "decision date missing or not YYYY-MM-DD"; fi

if [ "$fail" -eq 0 ]; then echo "RELEASE-CHECK: PASS"; else echo "RELEASE-CHECK: FAIL"; fi
exit "$fail"
