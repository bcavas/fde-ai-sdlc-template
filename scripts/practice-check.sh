#!/usr/bin/env bash
# Compares what the team did with docs/WORKFLOW.md, from merged pull requests and files in the repository.
# Prints a Markdown report; the delivery-metrics skill says how to read it. No AI credits, changes nothing.
# Usage: scripts/practice-check.sh <owner/repo> [since, YYYY-MM-DD]     looks at the last 100 closed pull requests
# Needs: gh (signed in), jq. Run it on an up-to-date main.
set -uo pipefail
cd "$(dirname "$0")/.."
repo="${1:-}"; since="${2:-}"
[[ "$repo" == */* ]] || { echo "Usage: $0 <owner/repo> [since, YYYY-MM-DD]"; exit 2; }
command -v gh >/dev/null && command -v jq >/dev/null || { echo "Needs gh and jq."; exit 2; }
jq() { command jq "$@" | tr -d '\r'; }   # jq on Windows ends lines with CR LF
prs="$(gh api "repos/$repo/pulls?state=closed&sort=updated&direction=desc&per_page=100")" || { echo "Cannot read pull requests of $repo."; exit 1; }

echo "# Practice check: $repo${since:+, merged since $since}"
echo
echo "| PR | Branch | Open to merge | Human approvals | review.md |"
echo "|---|---|---|---|---|"
merged=0; no_approval=0; no_review=0; fast=0
while IFS=$'\t' read -r number branch author minutes; do
  [ -z "$number" ] && continue
  merged=$((merged + 1))
  approvals="$(gh api "repos/$repo/pulls/$number/reviews?per_page=100" \
    | jq --arg a "$author" '[.[] | select(.state == "APPROVED" and .user.type == "User" and .user.login != $a) | .user.login] | unique | length')"
  [ -n "$approvals" ] || approvals="unknown"
  [ "$approvals" = 0 ] && no_approval=$((no_approval + 1))
  review="n/a"
  if [[ "$branch" == work/* ]]; then
    if [ -f "docs/work/${branch#work/}/review.md" ]; then review=yes; else review="**no**"; no_review=$((no_review + 1)); fi
  fi
  [ "$minutes" -lt 15 ] && fast=$((fast + 1))
  echo "| #$number | \`$branch\` | $minutes min | $approvals | $review |"
done < <(jq -r --arg since "$since" '.[] | select(.merged_at != null and .merged_at >= $since)
  | [.number, .head.ref, .user.login, (((.merged_at | fromdate) - (.created_at | fromdate)) / 60 | floor)] | @tsv' <<<"$prs")

lessons="$(sed '/<!--/,/-->/d' docs/lessons.md 2>/dev/null | grep -c '^## ')"
echo
echo "- Merged pull requests: $merged"
echo "- Merged with no human approval other than the author's: $no_approval"
echo "- Merged from \`work/*\` with no review.md: $no_review"
echo "- Merged less than 15 minutes after opening: $fast"
echo "- Lessons recorded in docs/lessons.md: $lessons"
