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

TEST_FILE_REGEX='' PROD_DEPLOY_REGEX='' SOURCE_PATH_REGEX='' PROTECTED_BRANCHES_REGEX='^(main|master)$' FORMAT_CMD=''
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

# The command without heredoc bodies, so text being written or committed is not read as shell syntax.
strip_heredocs() {
  awk '
    end != "" { line = $0; sub(/^\t+/, "", line); if (line == end) end = ""; next }
    { print }
    match($0, /<<-?[ \t]*["\047\\]?[A-Za-z_][A-Za-z0-9_]*/) && !/<<</ {
      end = substr($0, RSTART, RLENGTH); sub(/^<<-?[ \t]*["\047\\]?/, "", end)
    }'
}

# Files a shell command writes, as far as patterns can tell: redirects, tee, and in-place sed or perl. One per line,
# relative to the project root; paths outside the project are dropped. A script that writes files itself is not seen.
shell_write_targets() {
  strip_heredocs <<<"$1" | sed -E 's/(&&|\|\||;[[:space:]]|[[:space:]]\|[[:space:]])/\
/g' | while IFS= read -r seg; do
    grep -oE '(^|[^0-9&>=-])>>?\|?[[:space:]]*[^[:space:]&|;<>()]+' <<<"$seg" | sed -E 's/^[^>]*>>?\|?[[:space:]]*//'
    if grep -Eq '(^|[[:space:]])tee[[:space:]]' <<<"$seg"; then
      sed -E 's/^(.*[[:space:]])?tee[[:space:]]//; s/[<>|].*//' <<<"$seg" | tr -s '[:space:]' '\n'
    elif grep -Eq '(^|[[:space:]])(sed|perl)[[:space:]](.*[[:space:]])?(-[A-Za-z]*i|--in-place)' <<<"$seg"; then
      # Drop the s/a/b/ or y/a/b/ expression, which can look like a path.
      sed -E 's/^(.*[[:space:]])?(sed|perl)[[:space:]]//' <<<"$seg" | tr -s '[:space:]' '\n' | grep -Ev "^[\"']?[sy][^A-Za-z0-9_.-]"
    fi
  done | while IFS= read -r p; do
    p="${p//[\"\']/}"
    case "$p" in "$PROJECT_DIR"/*) p="${p#"$PROJECT_DIR"/}" ;; esac
    p="${p#./}"
    case "$p" in ''|-*|/*|'~'*) continue ;; esac
    printf '%s\n' "$p"
  done
}

# Files that rm, mv, cp, chmod and similar commands change, one per line. Copying from a file does not change it, so
# for cp and ln only the destination counts.
# COMMAND_PREFIX is what may stand before a command: brackets, quotes, sudo, xargs or git, shell keywords, VAR=value, bash -c.
COMMAND_PREFIX='[[:space:]({!"`$]'"|'"'|(sudo|xargs|then|do|else|command|env|time|nohup|git)([[:space:]]+-[^[:space:]]+)*[[:space:]]'
COMMAND_PREFIX="$COMMAND_PREFIX"'|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]|(bash|sh|zsh)[[:space:]]+-[a-z]*c[[:space:]]'
file_command_targets() {
  strip_heredocs <<<"$1" | tr ';|&' '\n\n\n' | while IFS= read -r seg; do
    seg=$(sed -E "s/^($COMMAND_PREFIX)*//" <<<"$seg")
    grep -Eq '^(/usr)?(/bin/)?(rm|mv|cp|ln|chmod|truncate)([[:space:]]|$)' <<<"$seg" || continue
    name="${seg%%[[:space:]]*}"; name="${name##*/}"
    words=()
    while IFS= read -r w; do
      w="${w//[\"\'\`()\{\}]/}"
      case "$w" in ''|-*) ;; *) words+=("$w") ;; esac
    done < <(tr -s '[:space:]' '\n' <<<"${seg#*[[:space:]]}" | grep -vE '^[0-9]*[<>]')
    [ "${#words[@]}" -gt 0 ] || continue
    last="${words[${#words[@]}-1]}"
    case "$name" in
      cp|ln) printf '%s\n' "$last" ;;
      *) printf '%s\n' "${words[@]}" ;;
    esac
    # Copying or moving into a folder writes a file of the same name there.
    case "$name" in cp|ln|mv)
      if [[ "$last" == */ ]] || [ -d "$PROJECT_DIR/${last#"$PROJECT_DIR"/}" ]; then
        for w in "${words[@]}"; do printf '%s/%s\n' "${last%/}" "$(basename -- "$w")"; done
      fi ;;
    esac
  done | while IFS= read -r p; do
    case "$p" in "$PROJECT_DIR"/*) p="${p#"$PROJECT_DIR"/}" ;; esac
    p="${p#./}"
    case "$p" in ''|/*|'~'*) continue ;; esac
    printf '%s\n' "$p"
  done
}

# Paths quoted inside a script passed to an interpreter (python3 - <<EOF, node -e "...") that also writes files.
inline_script_paths() {
  grep -Eq '(^|[[:space:];&|/])(python[0-9.]*|node|ruby|perl)[[:space:]]([^|]*[[:space:]])?(-[ceE]?([[:space:]]|$)|<<)' <<<"$1" || return 0
  grep -Eq "write_text|write_bytes|writeFile|appendFile|File\.write|open\([^)]*,[[:space:]]*(mode=)?[\"'][rb+]*[wax]" <<<"$1" || return 0
  grep -oE "[\"'][^\"'[:space:]]+[\"']" <<<"$1" | tr -d "\"'" | sed -E "s#^\./##"
}

decide() {
  jq -cn --arg d "$1" --arg r "$2" '{permissionDecision: $d, permissionDecisionReason: $r}'
  exit 0
}
deny() { decide deny "$1"; }
ask()  { decide ask "$1"; }
