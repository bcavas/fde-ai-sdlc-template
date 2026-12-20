#!/usr/bin/env bash
# Fails if the repository refers to any outside template or repository it must not depend on.
# This template is standalone: it was seeded once and is maintained only where it lives now.
# Patterns are listed in .sdlc/forbidden-references (one extended regex per line). No AI credits.
set -uo pipefail
cd "$(dirname "$0")/.."
list=.sdlc/forbidden-references
[ -f "$list" ] || { echo "CHECK-STANDALONE: PASS (no $list)"; exit 0; }
fail=0
while IFS= read -r re || [ -n "$re" ]; do
  re="${re%%#*}"; re="$(echo "$re" | xargs)"
  [ -z "$re" ] && continue
  hits="$(git grep -nIiE -- "$re" -- . ":(exclude)$list" ":(exclude)scripts/check-standalone.sh" 2>/dev/null || true)"
  if [ -n "$hits" ]; then echo "FAIL reference matching '$re':"; echo "$hits" | sed 's/^/  /'; fail=1; fi
done < "$list"
# Copilot also loads skills and hooks from .claude/, so another tool's configuration there would change its behaviour.
if [ -n "$(git ls-files .claude 2>/dev/null)" ]; then echo "FAIL .claude/ is tracked: Copilot would load it; keep configuration in .github/"; fail=1; fi
# Submodules would pull another repository in at clone time.
if [ -f .gitmodules ]; then echo "FAIL .gitmodules present: this template must not depend on another repository"; fail=1; fi
if [ "$fail" -eq 0 ]; then echo "CHECK-STANDALONE: PASS"; else echo "CHECK-STANDALONE: FAIL"; exit 1; fi
