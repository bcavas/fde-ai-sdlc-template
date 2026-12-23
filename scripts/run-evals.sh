#!/usr/bin/env bash
# Runs evals/*/prompt.md through Copilot CLI non-interactively in a throwaway worktree, then each check.sh.
# An optional setup.sh first builds the starting state in the worktree; it is committed as $EVAL_BASE.
# Usage: scripts/run-evals.sh [prefix]     e.g. scripts/run-evals.sh 027
#        scripts/run-evals.sh --changed <base ref>     only the evals this branch can affect (scripts/select-evals.sh)
# In a pull request's workflow run it uses --changed with the pull request's base branch by itself.
# Locally it uses your Copilot sign-in; in Actions, .github/workflows/evals.yml provides GITHUB_TOKEN.
# Each eval is one Copilot session and uses AI credits.
set -uo pipefail
cd "$(dirname "$0")/.."
base=""
if [ "${1:-}" = "--changed" ]; then
  base="${2:?--changed needs a base ref}"; shift 2
elif [ "${GITHUB_EVENT_NAME:-}" = "pull_request" ] && [ -z "${1:-}" ]; then
  # Actions checks out the merge commit, so its difference from the base branch is exactly the pull request.
  git fetch -q --depth=1 origin "$GITHUB_BASE_REF" || { echo "Cannot fetch $GITHUB_BASE_REF to compare with."; exit 1; }
  base="$(git rev-parse FETCH_HEAD)"
fi
if [ -n "$base" ]; then
  selected="$(scripts/select-evals.sh "$base")" || exit 1
  if [ -z "$selected" ]; then echo "evals: none affected by this change"; exit 0; fi
  echo "Evals affected by this change:"; sed 's/^/  /' <<<"$selected"
fi
command -v copilot >/dev/null 2>&1 || { echo "Copilot CLI not found. Install: npm install -g @github/copilot"; exit 2; }
filter="${1:-}"
pass=0; fail=0
stopped_in_a_row=0   # evals in a row where Copilot itself stopped with an error
keep="${EVAL_KEEP_DIR:-}"   # set to a folder to keep each eval's records (the CI workflow uploads them)
for dir in evals/*/; do
  [ -f "$dir/check.sh" ] && [ -f "$dir/prompt.md" ] || continue
  name="$(basename "$dir")"
  [[ -n "$filter" && "$name" != "$filter"* ]] && continue
  if [ -n "$base" ] && ! grep -Fxq -- "$name" <<<"$selected"; then continue; fi
  tmp="$(mktemp -d)"; wt="$tmp/wt"
  git worktree add -q --detach "$wt" HEAD
  # Records are kept outside the worktree so check.sh can see which skills and tools ran.
  export EVAL_TRANSCRIPT="$tmp/transcript.jsonl" EVAL_TOOL_LOG="$tmp/tools.jsonl"
  : >"$EVAL_TOOL_LOG"
  if [ -f "$dir/setup.sh" ]; then
    if ! ( cd "$wt" && bash -e "$OLDPWD/$dir/setup.sh" && git add -A \
           && git -c user.name=evals -c user.email=evals@users.noreply.github.com commit -q --allow-empty -m "chore: eval starting state" ) >"$tmp/setup.log" 2>&1; then
      echo "FAIL $name (setup.sh failed: $(tail -1 "$tmp/setup.log"))"; fail=$((fail+1))
      git worktree remove --force "$wt"; rm -rf "$tmp"; continue
    fi
  fi
  EVAL_BASE="$(git -C "$wt" rev-parse HEAD)"; export EVAL_BASE
  # --trust-folder loads this checkout's skills, agents and hooks for this one session only.
  # Pushes are denied so an eval can never publish anything.
  ( cd "$wt" && copilot -p "$(cat "$OLDPWD/$dir/prompt.md")" --trust-folder --allow-all-tools --no-ask-user \
      --deny-tool='shell(git push)' --output-format json >"$EVAL_TRANSCRIPT" 2>"$tmp/stderr.log" ); rc=$?
  # A session that stopped with an error proves nothing, even if the check finds nothing wrong (035 expects no change).
  if ( cd "$wt" && bash "$OLDPWD/$dir/check.sh" ) && [ "$rc" -eq 0 ]; then echo "PASS $name"; pass=$((pass+1)); else
    echo "FAIL $name"; fail=$((fail+1))
    # Say whether Copilot stopped (credits, rate limit, sign-in, outage) or finished and did the wrong thing.
    echo "  copilot exit code $rc; last error output: $(tail -c 600 "$tmp/stderr.log" | tr '\n' ' ')"
    jq -Rrc 'fromjson? | select((.type // "") | tostring | test("error|abort"; "i"))' "$EVAL_TRANSCRIPT" 2>/dev/null | tail -2 | cut -c1-600 | sed 's/^/  event: /'
  fi
  if [ "$rc" -eq 0 ]; then stopped_in_a_row=0; else stopped_in_a_row=$((stopped_in_a_row+1)); fi
  if [ -n "$keep" ]; then mkdir -p "$keep/$name" && cp "$tmp"/*.jsonl "$tmp/stderr.log" "$keep/$name/" 2>/dev/null; fi
  git worktree remove --force "$wt"; rm -rf "$tmp"
  if [ "$stopped_in_a_row" -ge 3 ]; then
    echo "Stopping: Copilot ended with an error in 3 evals in a row, so the rest would say nothing about the skills."
    break
  fi
done
echo "evals: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
