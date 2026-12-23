#!/usr/bin/env bash
# Checks that scripts/check-skills.sh reports what Copilot CLI says about skills, on any operating system, with a
# stand-in `copilot`. No AI credits. Run after changing that script.
set -uo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
# macOS and Git for Windows can lack `timeout`, so make it fail everywhere.
printf '#!/bin/sh\nexit 127\n' > "$tmp/timeout"; chmod +x "$tmp/timeout"
pass=0; fail=0
expect() { # name, pass|fail, text the output must contain, body of the stand-in copilot
  local out rc got=pass
  printf '#!/bin/sh\n%s\n' "$4" > "$tmp/copilot"; chmod +x "$tmp/copilot"
  out="$(PATH="$tmp:$PATH" COPILOT_LIST_SECONDS=2 scripts/check-skills.sh 2>&1)"; rc=$?
  [ "$rc" -ne 0 ] && got=fail
  if [ "$got" = "$2" ] && grep -Fq -- "$3" <<<"$out"; then pass=$((pass + 1)); return; fi
  fail=$((fail + 1)); echo "FAIL $1: expected $2 with '$3', got $got:"; sed 's/^/    /' <<<"$out"
}
expect "every skill loads"       pass "Copilot loads them all"     'echo "Project skills:"'
expect "a skill fails to load"   fail "bad/SKILL.md"               'echo "The following skills failed to load:"; echo "  bad/SKILL.md: broken"'
expect "the same, with an error" fail "bad/SKILL.md"               'echo "The following skills failed to load:"; echo "  bad/SKILL.md: broken"; exit 1'
expect "Copilot stops"           pass "Copilot's load check did not run" 'echo "no network"; exit 1'
expect "Copilot hangs"           pass "Copilot's load check did not run" 'exec sleep 20'
echo "check-skills: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
