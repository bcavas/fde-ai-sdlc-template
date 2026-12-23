#!/usr/bin/env bash
# Deterministic Gate 4 checks, run by /gate and, through scripts/ci-gate.sh, by the verify workflow. No AI credits.
# Usage: scripts/gate-check.sh [--ready] [work-item-folder] [base-branch]
#   With no folder, a work/NNNN-slug branch uses docs/work/NNNN-slug. Any other branch (the cloud agent's) uses the
#   one work item folder it changes.
#   --ready  also require review.md. The verify workflow passes it once the pull request is no longer a draft.
set -uo pipefail
cd "$(dirname "$0")/.."
TEST_FILE_REGEX=''
# shellcheck disable=SC1091
[ -f .sdlc/config.env ] && . .sdlc/config.env

ready=0
if [ "${1:-}" = "--ready" ]; then ready=1; shift; fi
branch="$(git rev-parse --abbrev-ref HEAD)"
item="${1:-}"
base="${2:-main}"
mb="$(git merge-base "$base" HEAD 2>/dev/null)" || mb=""
item_problem=""
if [ -z "$item" ]; then
  item="docs/work/${branch##*/}"
  if [[ "$branch" != work/* ]] && [ -n "$mb" ]; then
    folders="$(git diff --name-only "$mb" HEAD | sed -nE 's#^(docs/work/[0-9]{4}-[^/]+)/.*#\1#p' | sort -u)"
    case "$(grep -c . <<<"$folders")" in
      0) item_problem="this branch changes no docs/work/NNNN-slug folder, so its approved plan can't be found (start the cloud agent from the work/NNNN-slug branch)" ;;
      1) item="$folders" ;;
      *) item_problem="this branch changes more than one work item: $(tr '\n' ' ' <<<"$folders")" ;;
    esac
  fi
fi
fail=0
ok()   { echo "  OK    $1"; }
bad()  { echo "  FAIL  $1"; fail=1; }
warn() { echo "  WARN  $1"; }

# This branch's own commits. Merges are left out: CI checks a merge commit, and work branches merge main to stay
# up to date, so neither those merges nor the commits they bring in belong to this work item.
own_commits() { git log --no-merges HEAD "^$base" "$@"; }
regex_escape() { sed 's/[][\.*^$+?(){}|/]/\\&/g' <<<"$1"; }

# Does plan.md name this exact file, or this folder (`src/ui/`, `src/ui/*`)? Naming src/ui/a.ts does not name src/.
plan_names_file() {
  grep -Eq -- "(^|[^A-Za-z0-9_./-])(\./)?$(regex_escape "$1")($|[^A-Za-z0-9_./-]|\.($|[^A-Za-z0-9]))" "$item/plan.md"
}
plan_names_folder() {
  grep -Eq -- "(^|[^A-Za-z0-9_./-])(\./)?$(regex_escape "$1")/($|[^A-Za-z0-9_./{<-]|\.($|[^A-Za-z0-9]))" "$item/plan.md"
}
is_planned() {
  local p="$1"
  plan_names_file "$p" && return 0
  while [[ "$p" == */* ]]; do
    p="${p%/*}"
    plan_names_folder "$p" && return 0
  done
  return 1
}

echo "Gate 4 checks for $item (branch $branch, base $base)"

[ -n "$mb" ] || bad "cannot find merge base with $base"

# Bug-fix lane: /fix-bug allows a small fix with no intent, spec or plan. The branch must have none of the three,
# a reproduction commit, and only test/fix/docs/review/chore/lesson commits, so a feature cannot use it to skip
# Gates 1 to 3. It still needs the issue link checked below, and Gate 4 approval from the ruleset.
fix_lane=0
if [ -n "$mb" ] && [ ! -f "$item/intent.md" ] && [ ! -f "$item/spec.md" ] && [ ! -f "$item/plan.md" ]; then
  # Commits that change no file (the cloud agent opens with one) are left out by the path.
  subjects="$(own_commits --format=%s -- .)"
  if grep -Eq '^test\([^)]*\): reproduce' <<<"$subjects"; then
    other="$(grep -Ev '^(test|fix|docs|review|chore)(\(|:)|^lesson:' <<<"$subjects" || true)"
    if [ -z "$other" ]; then fix_lane=1; else warn "not a bug-fix branch, because of the commit: $(head -1 <<<"$other")"; fi
  fi
fi

echo "Artifacts:"
# A bug-fix branch has no folder to find until /gate writes review.md there.
[ -n "$item_problem" ] && [ "$fix_lane" -eq 0 ] && bad "$item_problem"
if [ "$fix_lane" -eq 1 ]; then
  ok "bug-fix branch: no intent, spec or plan needed"
  # Not a pipe: grep -q stops at the first match, git log then ends with an error, and pipefail reports no match.
  if grep -Eiq '^(issue|fix(es)?|close[sd]?|refs?):?[[:space:]]+(#|https://[^[:space:]]+/issues/)[0-9]+' <<<"$(own_commits --format=%B)"; then
    ok "a commit message links the issue"
  else
    bad "no commit message links the bug's issue (add a line such as 'Issue: #12' to the test or fix commit)"
  fi
else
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
fi

echo "Review:"
if [ -f "$item/review.md" ]; then
  ok "$item/review.md exists"
  reviewed="$(git log -1 --no-merges --format=%H -- "$item/review.md")"
  if [ -n "$reviewed" ] && [ -n "$(own_commits --format=%h "^$reviewed" -- . ':(exclude)docs')" ]; then
    warn "code changed after review.md was last committed (review the new commits and update it)"
  fi
elif [ "$ready" -eq 1 ]; then
  bad "$item/review.md missing (run /gate before marking the pull request ready, or turn it back into a draft)"
else
  warn "$item/review.md not written yet (needed before the pull request is marked ready)"
fi

echo "Verify:"
if out="$(scripts/verify.sh 2>&1)"; then ok "$(tail -1 <<<"$out")"; else bad "$(tail -1 <<<"$out")"; fi

if [ -f "$item/spec.md" ] && [ -f "$item/plan.md" ]; then
  echo "Requirements vs plan:"
  ids="$(sed -nE 's/^[-*][[:space:]]+\**([RN][0-9]+[a-z]?)\**:.*/\1/p' "$item/spec.md" | sort -u)"
  [ -z "$ids" ] && warn "no requirement IDs (R1, N1) found in spec.md"
  for id in $ids; do
    if grep -Eq -- "(^|[^A-Za-z0-9])$id([^A-Za-z0-9]|$)" "$item/plan.md"; then ok "$id is in plan.md"; else bad "$id is in spec.md but not in plan.md (give it a step and a proof)"; fi
  done
fi

echo "Diff vs plan:"
if [ -n "$mb" ] && [ -f "$item/plan.md" ]; then
  changed="$(git diff --name-only "$mb" HEAD | grep -v "^$item/" || true)"
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    if is_planned "$f"; then ok "$f is in plan.md"; else warn "$f is not named in plan.md (add it under Deviations if intended)"; fi
  done <<<"$changed"
  [ -z "$changed" ] && warn "no code changes outside the work item folder"
  # Entries such as "- src/a.ts (new, step 2): why". Patterns and unfilled placeholders are skipped.
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    [ -e "$f" ] || warn "$f is planned as new but does not exist (build it, or record the change under Deviations)"
  done < <(sed -nE 's/^[-*][[:space:]]+`?([^`[:space:]<>{}*]+)`?[[:space:]]+\(new[,)].*/\1/p' "$item/plan.md")
fi

echo "Tests untouched after reproduction:"
if [ -n "$mb" ]; then
  tc="$(own_commits --format=%H -E --grep='^test\([^)]*\): reproduce' | tail -1)"
  if [ -z "$tc" ]; then
    ok "no 'test(NNNN): reproduce' commit on this branch (not a /fix-bug branch)"
  elif [ -n "$TEST_FILE_REGEX" ]; then
    # Later reproductions may add tests (one per bug); any other commit that touches a test file fails.
    touched="$(own_commits --format=%H -E --invert-grep --grep='^test\([^)]*\): reproduce' "^$tc" \
      | while read -r c; do git show --format= --name-only "$c"; done | sort -u | grep -E -- "$TEST_FILE_REGEX" || true)"
    if [ -z "$touched" ]; then ok "no test files changed after $(git log -1 --format=%s "$tc")"; else bad "test files changed after reproduction: $touched"; fi
  fi
fi

if [ "$fail" -eq 0 ]; then echo "GATE-CHECK: PASS"; else echo "GATE-CHECK: FAIL"; fi
exit "$fail"
