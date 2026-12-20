#!/usr/bin/env bash
# Shared helpers for the Copilot guardrail hooks (Copilot CLI and Copilot cloud agent).
# A hook receives the tool call as JSON on stdin, in Copilot's camelCase format:
#   { "toolName": "edit", "toolArgs": { ... }, "cwd": "...", ... }
# toolArgs can arrive as an object or as a JSON string, so every reader below accepts both.
# Decisions are printed as one JSON object: {"permissionDecision": "deny"|"ask", "permissionDecisionReason": "..."}.
# Under the cloud agent there is no user, so "ask" is treated as "deny".
set -uo pipefail

if ! command -v jq >/dev/null 2>&1; then
  # preToolUse command hooks are fail-closed on a non-zero exit, so a missing jq blocks the tool call.
  echo "Guardrail hook: jq is required but not installed. Install jq (add it to copilot-setup-steps.yml for the cloud agent)." >&2
  exit 2
fi

INPUT="$(cat)"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || jq -r '.cwd // empty' <<<"$INPUT")"
PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
TOOL_NAME="$(jq -r '.toolName // .tool_name // ""' <<<"$INPUT")"
# toolArgs normalised to an object.
ARGS="$(jq -c '(.toolArgs // .tool_input // {}) | if type == "string" then (fromjson? // {"raw": .}) else . end' <<<"$INPUT")"

TEST_FILE_REGEX='' PROD_DEPLOY_REGEX='' PROTECTED_BRANCHES_REGEX='^(main|master)$' FORMAT_CMD=''
# shellcheck disable=SC1091
[ -f "$PROJECT_DIR/.sdlc/config.env" ] && . "$PROJECT_DIR/.sdlc/config.env"

# Paths the tool call writes to, relative to the project root, one per line.
# Covers edit/create style tools (path, file_path, filePath) and apply_patch style patches.
target_paths() {
  {
    jq -r '[.path, .file_path, .filePath, .filename] | map(select(type == "string")) | .[]' <<<"$ARGS"
    jq -r '[.patch, .input, .raw] | map(select(type == "string")) | .[]' <<<"$ARGS" \
      | sed -nE 's/^\*\*\* (Add|Update|Delete) File: (.*)$/\2/p; s/^\*\*\* Move to: (.*)$/\1/p'
  } | while IFS= read -r p; do
    [ -z "$p" ] && continue
    case "$p" in "$PROJECT_DIR"/*) p="${p#"$PROJECT_DIR"/}" ;; esac
    p="${p#./}"
    printf '%s\n' "$p"
  done
}

# Text the tool call writes, all fields joined.
written_content() {
  jq -r '[.file_text, .content, .new_str, .new_string, .newText, .text, .patch, .input, .raw, (.edits[]?.new_string), (.edits[]?.new_str)]
         | map(select(type == "string")) | join("\n")' <<<"$ARGS"
}

shell_command() { jq -r '.command // .cmd // .raw // ""' <<<"$ARGS"; }

decide() {
  jq -cn --arg d "$1" --arg r "$2" '{permissionDecision: $d, permissionDecisionReason: $r}'
  exit 0
}
deny() { decide deny "$1"; }
ask()  { decide ask "$1"; }
