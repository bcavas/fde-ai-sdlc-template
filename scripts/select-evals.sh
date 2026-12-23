#!/usr/bin/env bash
# Prints the evals that a change can affect, one folder name per line. No AI credits.
# scripts/run-evals.sh uses it on pull requests; the full set runs weekly and on demand.
# Usage: scripts/select-evals.sh <base ref>     compares HEAD with <base ref>
#   a skill's folder               evals whose check.sh expects that skill to load
#   an eval's folder               that eval
#   a path in a "# Covers:" line   the evals whose check.sh has that line (hooks, shared helpers)
#   AGENTS.md, .github/copilot-instructions.md
#                                  evals of the skills named on the changed lines, plus 001 as a basic check
set -uo pipefail
cd "$(dirname "$0")/.."
base="${1:-}"
[ -n "$base" ] && git rev-parse -q --verify "$base^{commit}" >/dev/null || { echo "Usage: $0 <base ref>" >&2; exit 2; }
INSTRUCTIONS="AGENTS.md .github/copilot-instructions.md"

changed="$(git diff --no-renames --name-only "$base" HEAD)"

evals_for_skill() { grep -lE "skill_loaded $1([^a-z-]|$)" evals/*/check.sh | cut -d/ -f2; }

{
  sed -nE 's#^\.github/skills/([^/]+)/.*#\1#p' <<<"$changed" | sort -u | while IFS= read -r skill; do
    evals_for_skill "$skill"
  done

  sed -nE 's#^evals/([0-9][^/]*)/.*#\1#p' <<<"$changed"

  for check in evals/*/check.sh; do
    for covered in $(sed -n 's/^# Covers: *//p' "$check"); do
      if awk -v p="$covered" 'index($0, p) == 1 { found = 1 } END { exit !found }' <<<"$changed"; then
        echo "$check" | cut -d/ -f2
      fi
    done
  done

  for file in $INSTRUCTIONS; do
    grep -Fxq "$file" <<<"$changed" || continue
    ls evals | grep '^001-'
    git diff --unified=0 "$base" HEAD -- "$file" | sed -E '1,/^@@/d' | grep -E '^[-+]' | grep -oE '`/?[a-z][a-z-]*`' | tr -d '`/' | sort -u \
      | while IFS= read -r skill; do [ -d ".github/skills/$skill" ] && evals_for_skill "$skill"; done
  done
} | sort -u | while IFS= read -r name; do
  # A deleted eval has nothing to run.
  [ -f "evals/$name/check.sh" ] && [ -f "evals/$name/prompt.md" ] && echo "$name"
done
exit 0
