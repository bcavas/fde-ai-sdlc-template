#!/usr/bin/env bash
# Applies changes to protected files that an agent proposed but may not make itself (.sdlc/protected-paths).
# The agent puts tested versions in docs/work/<item>/proposed/<same path>; a person runs this in a terminal on the
# work item branch, reads each diff and answers y or n. The result still goes through a reviewed pull request.
# Usage: scripts/apply-proposed.sh <item, e.g. 0002-enforcement-gaps>
set -uo pipefail
cd "$(dirname "$0")/.."
item="${1:-}"; item="${item#docs/work/}"; item="${item%/}"
src="docs/work/$item/proposed"
[ -n "$item" ] && [ -d "$src" ] || { echo "Usage: $0 <item>   (needs docs/work/<item>/proposed/)"; exit 2; }
[ -t 0 ] || { echo "Run this yourself in a terminal: it asks before each change."; exit 2; }
if [ -n "$(find "$src" -type l)" ]; then echo "Refusing: $src contains symbolic links."; exit 1; fi

applied=0; skipped=0
while IFS= read -r from <&3; do
  to="${from#"$src"/}"
  current="$to"; [ -e "$to" ] || current=/dev/null
  if cmp -s "$from" "$current"; then echo "SAME     $to"; continue; fi
  git --no-pager diff --no-index -- "$current" "$from"
  read -r -p "Apply this change to $to? [y/N] " answer
  if [[ "$answer" == [yY]* ]]; then
    mkdir -p "$(dirname "$to")" && cp -p "$from" "$to" || { echo "FAILED   $to"; exit 1; }
    echo "APPLIED  $to"; applied=$((applied + 1))
  else
    echo "SKIPPED  $to"; skipped=$((skipped + 1))
  fi
done 3< <(find "$src" -type f | sort)

echo "$applied applied, $skipped skipped"
[ "$applied" -eq 0 ] && exit 0
echo "Checking the guardrails:"
scripts/test-guardrails.sh || { echo "The guardrail self-test failed. Fix it or undo with git before committing."; exit 1; }
if [ "$skipped" -eq 0 ]; then echo "Next: git rm -r $src, then commit it together with the applied files."; fi
