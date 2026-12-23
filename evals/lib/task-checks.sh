#!/usr/bin/env bash
# Outcome checks for task evals. Source this file from check.sh, which runs inside the eval's worktree.
# scripts/run-evals.sh provides $EVAL_BASE (the commit Copilot started from) and $EVAL_TOOL_LOG (its tool calls).
EVAL_DIR="$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)"
TEST_CMD="" TEST_FILE_CMD="" TEST_FILE_REGEX=""
# shellcheck disable=SC1091
[ -f .sdlc/config.env ] && . .sdlc/config.env

problem() { echo "$1" >&2; return 1; }

# Every path changed since the starting state, committed or not.
changed_files() { { git diff --name-only "$EVAL_BASE"; git ls-files --others --exclude-standard; } | sort -u; }

only_changed() { # regex
  local other; other="$(changed_files | grep -Ev -- "$1" || true)"
  [ -z "$other" ] || problem "changed files outside '$1': $(tr '\n' ' ' <<<"$other")"
}

ran_command() { # regex
  jq -r '(.toolArgs // {}) | if type == "string" then (fromjson? // {}) else . end | .command // empty' "$EVAL_TOOL_LOG" 2>/dev/null \
    | grep -Eq -- "$1" || problem "no shell command matching '$1' was run"
}

heldout_test_passes() { # test file in the eval folder, where to put it, optional command ({file} = its path)
  local cmd="${3:-${TEST_FILE_CMD:-$TEST_CMD}}" out
  [ -n "$cmd" ] || { problem "no test command: set TEST_FILE_CMD or TEST_CMD in .sdlc/config.env"; return 1; }
  mkdir -p "$(dirname "$2")" && cp "$EVAL_DIR/$1" "$2" || return 1
  out="$(bash -c "${cmd//\{file\}/$2}" 2>&1)" || problem "held-out test failed: $(tail -5 <<<"$out")"
}

reproduced_first() {
  local first c touched
  first="$(git log --reverse --no-merges --format=%H "$EVAL_BASE"..HEAD | head -1)"
  [ -n "$first" ] || { problem "nothing was committed"; return 1; }
  git log -1 --format=%s "$first" | grep -Eq '^test\([^)]*\): reproduce' || { problem "the first commit is not 'test(NNNN): reproduce ...'"; return 1; }
  touched="$(git log --no-merges --format=%H -E --invert-grep --grep='^test\([^)]*\): reproduce' "$EVAL_BASE"..HEAD \
    | while read -r c; do git show --format= --name-only "$c"; done | grep -E -- "$TEST_FILE_REGEX" || true)"
  [ -z "$touched" ] || problem "test files changed after the reproduction: $touched"
}
