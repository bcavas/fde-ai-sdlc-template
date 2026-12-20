#!/usr/bin/env bash
# preToolUse (all tools): when EVAL_TOOL_LOG is set (scripts/run-evals.sh sets it), append the tool call as one
# JSON line so evals can see which skills and tools ran. Does nothing in normal sessions. Never blocks.
set -uo pipefail
[ -n "${EVAL_TOOL_LOG:-}" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0
jq -c '{toolName: (.toolName // .tool_name), toolArgs: (.toolArgs // .tool_input)}' >>"$EVAL_TOOL_LOG" 2>/dev/null || true
exit 0
