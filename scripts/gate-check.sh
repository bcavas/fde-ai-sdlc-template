#!/usr/bin/env bash
# Deterministic Gate 4 checks, run by /gate and by the verify workflow on work/* pull requests. No AI credits.
# Usage: scripts/gate-check.sh [work-item-folder] [base-branch]
set -uo pipefail
cd "$(dirname "$0")/.."
TEST_FILE_REGEX=''
# shellcheck disable=SC1091
[ -f .sdlc/config.env ] && . .sdlc/config.env

branch="$(git rev-parse --abbrev-ref HEAD)"
item="${1:-}"
if [ -z "$item" ]; then
  slug="${branch#work/}"
  item="docs/work/$slug"
fi
base="${2:-main}"
fail=0
ok()   { echo "  OK    $1"; }
bad()  { echo "  FAIL  $1"; fail=1; }
warn() { echo "  WARN  $1"; }

echo "Gate 4 checks for $item (branch $branch, base $base)"

echo "Artifacts:"
for f in intent spec plan; do
  p="$item/$f.md"
  if [ ! -f "$p" ]; then bad "$p missing"; continue; fi
  if ! grep -Eiq '^Decision:[[:space:]]*(accept|approved)' "$p"; then bad "$p has no accepted/approved Decision line"; continue; fi
  author="$(sed -nE 's/^Author:[[:space:]]*([^.]*)\..*/\1/p' "$p" | head -1 | xargs)"
  approvers="$(sed -nE 's/^Approved by:[[:space:]]*(.*)$/\1/p' "$p" | head -1)"
  if [ -z "$approvers" ] || grep -q '<' <<<"$approvers"; then bad "$p has no 'Approved by:' line with a name"; continue; fi
  if [ -n "$author" ] && grep -Fiwq -- "$author" <<<"$approvers"; then bad "$p was approved by its author ($author)"; continue; fi
  ok "$p gate passed (approved by $approvers)"
done

echo "Verify:"
if out="$(scripts/verify.sh 2>&1)"; then ok "$(tail -1 <<<"$out")"; else bad "$(tail -1 <<<"$out")"; fi

echo "Diff vs plan:"
mb="$(git merge-base "$base" HEAD 2>/dev/null)" || { bad "cannot find merge base with $base"; mb=""; }
if [ -n "$mb" ] && [ -f "$item/plan.md" ]; then
  changed="$(git diff --name-only "$mb" HEAD | grep -v "^$item/" || true)"
  unplanned=0
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    if grep -Fq -- "$f" "$item/plan.md"; then ok "$f is in plan.md"; else warn "$f is not named in plan.md (add it under Deviations if intended)"; unplanned=1; fi
  done <<<"$changed"
  [ -z "$changed" ] && warn "no code changes outside the work item folder"
fi

echo "Tests untouched after reproduction:"
if [ -n "$mb" ]; then
  tc="$(git log --format=%H --grep='^test(' "$mb"..HEAD | tail -1)"
  if [ -z "$tc" ]; then
    ok "no test( commit on this branch (not a /fix-bug branch)"
  elif [ -n "$TEST_FILE_REGEX" ]; then
    touched="$(git diff --name-only "$tc" HEAD | grep -E -- "$TEST_FILE_REGEX" || true)"
    if [ -z "$touched" ]; then ok "no test files changed after $(git log -1 --format=%s "$tc")"; else bad "test files changed after reproduction: $touched"; fi
  fi
fi

if [ "$fail" -eq 0 ]; then echo "GATE-CHECK: PASS"; else echo "GATE-CHECK: FAIL"; fi
exit "$fail"
