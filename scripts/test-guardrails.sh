#!/usr/bin/env bash
# Feeds simulated Copilot tool calls to the hooks in .github/hooks and checks each verdict. No AI credits.
# Run after creating a repo from this template and after changing .github/hooks or .sdlc/config.env.
# Tool calls are sent in three shapes (edit with an object, create with a JSON-string toolArgs, apply_patch)
# because Copilot surfaces differ in how they pass arguments.
set -uo pipefail
cd "$(dirname "$0")/.."
H=.github/hooks/scripts
pass=0; fail=0
verdict() { # hook json -> deny | ask | allow
  local out rc d
  out="$(printf '%s' "$2" | "$H/$1" 2>/dev/null)"; rc=$?
  if [ "$rc" -ne 0 ]; then echo deny; return; fi   # preToolUse command hooks are fail-closed
  d="$(jq -r '.permissionDecision // empty' <<<"$out" 2>/dev/null)"
  echo "${d:-allow}"
}
expect() { # name expected hook json
  local got; got="$(verdict "$3" "$4")"
  if [ "$got" = "$2" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $1: expected $2, got $got"; fi
}
edit()   { jq -nc --arg f "$1" --arg c "${2:-x}" '{toolName:"edit",toolArgs:{path:$f,old_str:"a",new_str:$c}}'; }
create() { jq -nc --arg f "$PWD/$1" --arg c "${2:-x}" '{toolName:"create",toolArgs:({path:$f,file_text:$c}|tojson)}'; }
patch()  { jq -nc --arg f "$1" --arg c "${2:-x}" '{toolName:"apply_patch",toolArgs:{input:("*** Begin Patch\n*** Update File: "+$f+"\n+"+$c+"\n*** End Patch")}}'; }
bash_()  { jq -nc --arg c "$1" '{toolName:"bash",toolArgs:{command:$c}}'; }

expect "protect .env"              deny  protect-paths.sh "$(edit .env)"
expect "protect hook script"       deny  protect-paths.sh "$(edit .github/hooks/scripts/lib.sh)"
expect "protect hook config"       deny  protect-paths.sh "$(create .github/hooks/guardrails.json)"
expect "protect CODEOWNERS"        deny  protect-paths.sh "$(edit .github/CODEOWNERS)"
expect "protect workflows"         deny  protect-paths.sh "$(patch .github/workflows/release.yml)"
expect "protect verify.sh"         deny  protect-paths.sh "$(edit scripts/verify.sh)"
expect "protect release-check.sh"  deny  protect-paths.sh "$(create scripts/release-check.sh)"
expect "allow normal file"         allow protect-paths.sh "$(edit src/app.txt)"
expect "allow normal patch"        allow protect-paths.sh "$(patch src/app.txt)"
expect "secret: private key"       deny  block-secrets.sh "$(edit a.txt "-----BEGIN PRIVATE $(printf KEY)-----")"
# Fake credentials are assembled at run time so the secret scanner in CI doesn't flag this file.
expect "secret: aws in create"     deny  block-secrets.sh "$(create a.txt "AKIA$(printf ABCDEFGHIJKLMNOP)")"
expect "secret: github in patch"   deny  block-secrets.sh "$(patch a.txt "ghp_$(printf abcdefghijklmnopqrstuvwxyz0123456789)")"
expect "no secret"                 allow block-secrets.sh "$(edit a.txt 'key = os.environ["KEY"]')"
created=0; [ -f .sdlc/fix-mode ] || { touch .sdlc/fix-mode; created=1; }
expect "fix-mode locks tests"      deny  guard-tests.sh "$(edit tests/example.test.js)"
expect "fix-mode locks via patch"  deny  guard-tests.sh "$(patch tests/example.test.js)"
expect "fix-mode allows code"      allow guard-tests.sh "$(edit src/example.js)"
[ "$created" -eq 1 ] && rm -f .sdlc/fix-mode
expect "tests editable otherwise"  allow guard-tests.sh "$(edit tests/example.test.js)"
expect "push to main asks"         ask   bash-gate.sh "$(bash_ 'git push origin main')"
expect "force push asks"           ask   bash-gate.sh "$(bash_ 'git push --force origin work/x')"
expect "push work branch"          allow bash-gate.sh "$(bash_ 'git push -u origin work/0001-x')"
expect "prod deploy asks"          ask   bash-gate.sh "$(bash_ 'npm run deploy:production')"
expect "shell write to .sdlc"      ask   bash-gate.sh "$(bash_ 'rm .sdlc/fix-mode')"
expect "shell write to hooks"      ask   bash-gate.sh "$(bash_ 'sed -i s/x/y/ .github/hooks/guardrails.json')"
expect "harmless command"          allow bash-gate.sh "$(bash_ 'ls -la')"

echo "guardrails: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
