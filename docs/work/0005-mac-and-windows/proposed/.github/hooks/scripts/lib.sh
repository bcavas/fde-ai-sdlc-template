#!/usr/bin/env bash
# Shared helpers for the Copilot guardrail hooks (Copilot CLI and Copilot cloud agent).
# A hook receives the tool call as JSON on stdin, in Copilot's camelCase format:
#   { "toolName": "edit", "toolArgs": { ... }, "cwd": "...", ... }
# toolArgs can arrive as an object or as a JSON string, so every reader below accepts both.
# Decisions are printed as one JSON object: {"permissionDecision": "deny"|"ask", "permissionDecisionReason": "..."}.
# Under the cloud agent there is no user, so "ask" is treated as "deny".
# On Windows, scripts/sh.cmd starts these scripts with Git's Bash. File paths then arrive as C:\a\b, and Copilot's shell
# tool is `powershell` instead of `bash`.
set -uo pipefail
# macOS and Windows treat .GitHub/Hooks as .github/hooks, so [[ ]] and case ignore capitals on every system.
shopt -s nocasematch

if ! command -v jq >/dev/null 2>&1; then
  # preToolUse command hooks are fail-closed on a non-zero exit, so a missing jq blocks the tool call.
  echo "Guardrail hook: jq is required but not installed. macOS: brew install jq. Windows: winget install jqlang.jq. Cloud agent: add it to copilot-setup-steps.yml." >&2
  exit 2
fi
# jq on Windows ends lines with CR LF. A stray CR would stop a path from matching .sdlc/protected-paths.
jq() { command jq "$@" | tr -d '\r'; }

INPUT="$(cat)"
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || jq -r '.cwd // empty' <<<"$INPUT")"
PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
TOOL_NAME="$(jq -r '.toolName // .tool_name // ""' <<<"$INPUT")"
# toolArgs normalised to an object.
if ! ARGS="$(jq -c '(.toolArgs // .tool_input // {}) | if type == "string" then (fromjson? // {"raw": .}) else . end' <<<"$INPUT")" || [ -z "$ARGS" ]; then
  echo "Guardrail hook: the tool call is not valid JSON." >&2
  exit 2
fi

TEST_FILE_REGEX='' PROD_DEPLOY_REGEX='' SOURCE_PATH_REGEX='' PROTECTED_BRANCHES_REGEX='^(main|master)$' FORMAT_CMD=''
# shellcheck disable=SC1091
[ -f "$PROJECT_DIR/.sdlc/config.env" ] && . "$PROJECT_DIR/.sdlc/config.env"

# Reads paths, one per line, and prints them with forward slashes and, inside the project, relative to its root.
relative_paths() {
  local p
  while IFS= read -r p || [ -n "$p" ]; do
    p="${p//\\//}"
    # Git Bash also writes C:/a as /c/a.
    [[ "$PROJECT_DIR" == [a-z]:/* && "$p" =~ ^/([a-z])/(.*)$ ]] && p="${BASH_REMATCH[1]}:/${BASH_REMATCH[2]}"
    [[ "$p" == "$PROJECT_DIR"/* ]] && p="${p:$((${#PROJECT_DIR} + 1))}"
    while [[ "$p" == ./* ]]; do p="${p#./}"; done
    [ -n "$p" ] && printf '%s\n' "$p"
  done
}

# Drops options and paths outside the project from relative_paths' output.
inside_project() {
  local p
  while IFS= read -r p; do
    case "$p" in -*|/*|'~'*|[a-z]:/*) ;; *) printf '%s\n' "$p" ;; esac
  done
}

# Paths the tool call writes to, relative to the project root, one per line.
# Covers edit/create style tools (path, file_path, filePath) and apply_patch style patches.
target_paths() {
  {
    jq -r '[.path, .file_path, .filePath, .filename] | map(select(type == "string")) | .[]' <<<"$ARGS"
    jq -r '[.patch, .input, .raw] | map(select(type == "string")) | .[]' <<<"$ARGS" \
      | sed -nE 's/^\*\*\* (Add|Update|Delete) File: (.*)$/\2/p; s/^\*\*\* Move to: (.*)$/\1/p'
  } | relative_paths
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
  done | tr -d "\"'" | relative_paths | inside_project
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
  done | relative_paths | inside_project
}

# Paths quoted inside a script passed to an interpreter (python3 - <<EOF, node -e "...") that also writes files.
inline_script_paths() {
  grep -Eq '(^|[[:space:];&|/])(python[0-9.]*|py|node|ruby|perl)(\.exe)?[[:space:]]([^|]*[[:space:]])?(-[ceE]?([[:space:]]|$)|<<)' <<<"$1" || return 0
  grep -Eq "write_text|write_bytes|writeFile|appendFile|File\.write|open\([^)]*,[[:space:]]*(mode=)?[\"'][rb+]*[wax]" <<<"$1" || return 0
  grep -oE "[\"'][^\"'[:space:]]+[\"']" <<<"$1" | tr -d "\"'" | sed -E "s#^\./##"
}

# PowerShell (Copilot's shell tool on Windows). The readers above also run on PowerShell commands, because redirects, git,
# python and aliases such as rm look the same; the functions below add what only PowerShell has.

# The command with forward slashes, without here-string bodies, and with continued lines (a trailing `) joined.
plain_powershell() {
  tr '\\' '/' <<<"$1" | awk '
    end != "" { if (index($0, end) == 1) { $0 = substr($0, 3); end = "" } else next }
    /@"[ \t\r]*$/ { sub(/@"[ \t\r]*$/, ""); end = "\"@" }
    /@\047[ \t\r]*$/ { sub(/@\047[ \t\r]*$/, ""); end = "\047@" }
    /`[ \t\r]*$/ || end != "" { sub(/`[ \t\r]*$/, " "); printf "%s", $0; next }
    { print }'
}

PS_WRITE='set-content|add-content|clear-content|out-file|tee-object|new-item|export-csv|export-clixml|sc|ac|clc|ni|tee'
PS_CHANGE='remove-item|move-item|copy-item|rename-item|set-itemproperty|ri|rm|rmdir|rd|del|erase|mi|mv|move|cpi|cp|copy|rni|ren'
# Files that PowerShell commands write ("write") or also delete, move and copy over ("change"), one per line.
powershell_targets() { # write|change, output of plain_powershell
  [ "$TOOL_NAME" = powershell ] || return 0
  local names="$PS_WRITE" statement seg name rest w next last words found
  [ "$1" = change ] && names="$PS_WRITE|$PS_CHANGE"
  # Most commands name none of these, and starting programs is slow on Windows.
  if [[ "$2" =~ (^|[^a-z0-9_-])($names)([^a-z0-9_-]|$) ]]; then
    while IFS= read -r statement; do
      found=''
      while IFS= read -r seg; do
        [[ "$seg" =~ (^|[[:space:]\(\{=])($names)[[:space:]]+(.*)$ || "$seg" =~ (^|[[:space:]\(\{=])($names)()$ ]] || continue
        name="${BASH_REMATCH[2]}"; rest="${BASH_REMATCH[3]}"
        words=(); next=''; last=''
        # Splitting on spaces and commas; no file name expansion.
        set -f
        for w in ${rest//,/ }; do
          w="${w//[\"\'()\{\}]/}"
          [[ "$w" == '$pwd/'* ]] && w="${w:5}"
          case "$next" in
            path) words+=("$w"); last="$w"; next=''; continue ;;
            to) last="$w"; words+=("$w"); next=done; continue ;;
            text) case "$w" in -path|-literalpath|-filepath) next=path ;; esac; continue ;;
          esac
          case "$w" in
            '') ;;
            -path|-literalpath|-filepath) next=path ;;
            -destination|-newname) next=to ;;
            # What follows is text to write, not a file.
            -value|-inputobject) next=text ;;
            -encoding|-itemtype|-type|-filter|-include|-exclude|-erroraction|-ea|-width|-delimiter) next=skip ;;
            -*) ;;
            *) if [ "$next" = skip ]; then next=''; continue; fi
               words+=("$w"); [ "$next" = done ] || last="$w"
               # The second word given to a content command is the text.
               [[ "$name" =~ ^($PS_WRITE)$ ]] && next=text ;;
          esac
        done
        set +f
        # No file named, or only a variable: it comes from the rest of the statement (Get-ChildItem x | Remove-Item).
        if [ "${#words[@]}" -eq 0 ] || [[ "${words[0]}" == *\$* ]]; then found=pipeline; continue; fi
        case "$name" in
          copy-item|cpi|cp|copy) printf '%s\n' "$last" ;;
          *) printf '%s\n' "${words[@]}" ;;
        esac
        # Copying or moving into a folder writes a file of the same name there.
        case "$name" in copy-item|cpi|cp|copy|move-item|mi|mv|move)
          for w in "${words[@]}"; do printf '%s/%s\n' "${last%/}" "${w##*/}"; done ;;
        esac
      done <<<"${statement//|/$'\n'}"
      if [ "$found" = pipeline ]; then tr -s '[:space:]|(){},' '\n' <<<"$statement" | tr -d "\"'*"; fi
    done <<<"${2//;/$'\n'}"
  fi | relative_paths | inside_project
  # .NET calls: [IO.File]::WriteAllText("path", ...)
  if [[ "$2" == *"File]::"* ]] && grep -Eiq 'File\]::(Write|Append|Create|Delete|Move|Copy|Replace|Open)' <<<"$2"; then
    grep -oE "[\"'][^\"'[:space:]]+[\"']" <<<"$2" | tr -d "\"'" | relative_paths | inside_project
  fi
}

decide() {
  jq -cn --arg d "$1" --arg r "$2" '{permissionDecision: $d, permissionDecisionReason: $r}'
  exit 0
}
deny() { decide deny "$1"; }
ask()  { decide ask "$1"; }
