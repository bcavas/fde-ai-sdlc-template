#!/usr/bin/env bash
# Lints .github/skills/*/SKILL.md. Deterministic, no AI credits. Exits non-zero on any failure.
# Checks: frontmatter present; name matches folder; description present and under 1024 chars;
# body under 500 lines; no clash with Copilot CLI's built-in slash commands; relative links resolve;
# model-invoked skills (no disable-model-invocation) cite their sources in a "## Sources" section;
# files and folders that AGENTS.md and .github/copilot-instructions.md name exist; every model-invoked skill has an
# eval, and paths in evals' "# Covers:" lines exist, so scripts/select-evals.sh can find them.
set -uo pipefail
cd "$(dirname "$0")/.."
# Copilot CLI built-in slash commands (from `copilot help commands`, CLI 1.0.129). A skill with one of these names
# can't be invoked as /<name>. Extend when Copilot adds commands.
BUNDLED='^(after|agent|ahp|allow-all|app|ask|autopilot|changelog|chronicle|clear|collect-debug-logs|compact|computer|config|context|copy|cwd|delegate|diagnose|diff|env|environments|every|exit|experimental|feedback|fleet|footer|fork|help|ide|index|init|instructions|login|lsp|mcp|memory|model|move|permissions|plan|plugin|pr|remote|rename|research|reset-allowed-tools|resume|review|rewind|rubber-duck|sandbox|security-review|session|settings|share|skills|statusline|tasks|terminal-setup|theme|update|usage|version|worktree)$'
fail=0; count=0
err() { echo "FAIL $1: $2"; fail=$((fail + 1)); }
for f in .github/skills/*/SKILL.md; do
  count=$((count + 1))
  dir="$(basename "$(dirname "$f")")"
  if [ "$(head -1 "$f")" != "---" ]; then err "$dir" "no YAML frontmatter"; continue; fi
  fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")"
  name="$(printf '%s\n' "$fm" | sed -n 's/^name: *//p' | head -1)"
  desc="$(printf '%s\n' "$fm" | sed -n 's/^description: *//p' | head -1)"
  [ "$name" = "$dir" ] || err "$dir" "frontmatter name '$name' does not match folder"
  [ -n "$desc" ] || err "$dir" "missing description"
  # Copilot uses a strict YAML parser: an unquoted value containing ": " fails to load (some other agents tolerate it).
  if [[ "$desc" == *": "* && "$desc" != \"* && "$desc" != \'* ]]; then
    err "$dir" "description contains ': ' and is not quoted; Copilot will fail to load it"
  fi
  desc="${desc#\"}"; desc="${desc%\"}"
  [ "${#desc}" -le 1024 ] || err "$dir" "description is ${#desc} chars (max 1024)"
  [[ "$dir" =~ $BUNDLED ]] && err "$dir" "name clashes with a Copilot CLI built-in command"
  lines="$(wc -l < "$f")"
  [ "$lines" -lt 500 ] || err "$dir" "SKILL.md is $lines lines; move detail into supporting files"
  if ! printf '%s\n' "$fm" | grep -q '^disable-model-invocation: *true'; then
    grep -q '^## Sources' "$f" || err "$dir" "model-invoked skill has no '## Sources' section"
    grep -qE "skill_loaded $dir([^a-z-]|$)" evals/*/check.sh || err "$dir" "model-invoked skill has no eval that expects it to load"
  fi
  for doc in "$f" "$(dirname "$f")"/references/*.md; do
    [ -f "$doc" ] || continue
    while IFS= read -r link; do
      target="${link%%#*}"
      [ -z "$target" ] && continue
      [ -e "$(dirname "$doc")/$target" ] || err "$dir" "broken link '$link' in $(basename "$doc")"
    done < <(grep -oE '\]\([^)#:]+(#[^)]*)?\)' "$doc" | sed -E 's/^\]\(//; s/\)$//')
  done
done
# Instructions that name a missing file mislead every session. Exceptions: files a workflow step creates later.
CREATED_LATER='^(\.sdlc/fix-mode|docs/engagement/working-agreement\.md)$'
for doc in AGENTS.md .github/copilot-instructions.md; do
  [ -f "$doc" ] || continue
  while IFS= read -r p; do
    [[ "$p" == *NNNN* || "$p" == *[\<\*\{]* || "$p" =~ $CREATED_LATER ]] && continue
    [ -e "$p" ] || err "$doc" "names '$p', which does not exist"
  done < <(grep -oE '`(\.github|\.sdlc|docs|scripts|evals)/[^` ]*`' "$doc" | tr -d '`' | sort -u)
done
for check in evals/*/check.sh; do
  for covered in $(sed -n 's/^# Covers: *//p' "$check"); do
    [ -e "$covered" ] || err "$check" "covers '$covered', which does not exist"
  done
done
# If Copilot CLI is installed, ask it directly which skills fail to load (no AI credits; no sign-in needed).
# The time limit is done here because macOS has no `timeout` command.
copilot_skill_list() { # output file, seconds
  local pid deadline=$((SECONDS + $2))
  copilot skill list >"$1" 2>&1 </dev/null & pid=$!
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$SECONDS" -ge "$deadline" ]; then kill "$pid"; wait "$pid" 2>/dev/null; return 124; fi
    sleep 0.2
  done
  wait "$pid"
}
if ! command -v copilot >/dev/null 2>&1; then
  load_check="Copilot's load check did not run: Copilot CLI is not installed"
else
  list="$(mktemp)"
  copilot_skill_list "$list" "${COPILOT_LIST_SECONDS:-60}"; rc=$?
  if grep -q 'failed to load' "$list"; then
    err "copilot" "$(sed -n '/failed to load/,$p' "$list" | tr '\r\n' '  ')"
  elif [ "$rc" -eq 0 ]; then
    load_check="Copilot loads them all"
  else
    load_check="Copilot's load check did not run: 'copilot skill list' ended with code $rc"
  fi
  rm -f "$list" 2>/dev/null
fi
if [ "$fail" -eq 0 ]; then echo "CHECK-SKILLS: PASS ($count skills; $load_check)"; else echo "CHECK-SKILLS: FAIL ($fail problem(s))"; exit 1; fi
