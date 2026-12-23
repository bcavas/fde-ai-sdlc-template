#!/usr/bin/env bash
# Feeds simulated Copilot tool calls to the hooks in .github/hooks and checks each verdict. No AI credits.
# Run after creating a repo from this template and after changing .github/hooks or .sdlc/config.env.
# Tool calls are sent in three shapes (edit with an object, create with a JSON-string toolArgs, apply_patch)
# because Copilot surfaces differ in how they pass arguments.
set -uo pipefail
cd "$(dirname "$0")/.."
H=.github/hooks/scripts
jq() { command jq "$@" | tr -d '\r'; }   # jq on Windows ends lines with CR LF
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
ps_()    { jq -nc --arg c "$1" '{toolName:"powershell",toolArgs:{command:$c}}'; }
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
expect "redirect into verify"      ask   bash-gate.sh "$(bash_ 'echo exit 0 > scripts/verify.sh')"
expect "rm -rf .github"            ask   bash-gate.sh "$(bash_ 'cd . && sudo rm -rf .github')"
expect "copy over gate-check"      ask   bash-gate.sh "$(bash_ 'cp /tmp/x.sh scripts/gate-check.sh')"
expect "copy verify into scripts"  ask   bash-gate.sh "$(bash_ 'cp /tmp/verify.sh scripts/')"
expect "move config away"          ask   bash-gate.sh "$(bash_ 'mv .sdlc/config.env /tmp/x')"
expect "rm without a space"        ask   bash-gate.sh "$(bash_ 'true;rm "$PWD/.sdlc/fix-mode"')"
expect "rm inside bash -c"         ask   bash-gate.sh "$(bash_ 'bash -c "rm .sdlc/fix-mode"')"
expect "rm through xargs"          ask   bash-gate.sh "$(bash_ 'ls .sdlc/* | xargs rm -f')"
expect "rm in a for loop"          ask   bash-gate.sh "$(bash_ 'for f in .sdlc/*; do rm $f; done')"
expect "find -exec rm"             ask   bash-gate.sh "$(bash_ 'find .github/hooks -type f -exec rm {} +')"
expect "git rm"                    ask   bash-gate.sh "$(bash_ 'git rm -q .github/workflows/verify.yml')"
expect "write .env"                ask   bash-gate.sh "$(bash_ 'echo A=1 >> .env')"
expect "python writes config"      ask   bash-gate.sh "$(bash_ $'python3 - <<EOF\nopen(".sdlc/config.env","w").write("")\nEOF')"
# Running, reading or copying from a guardrail file changes nothing.
expect "verify piped to tail"      allow bash-gate.sh "$(bash_ 'scripts/verify.sh 2>&1 | tail -5')"
expect "gate-check to /tmp"        allow bash-gate.sh "$(bash_ 'scripts/gate-check.sh > /tmp/gate.txt 2>&1; tail -3 /tmp/gate.txt')"
expect "read config"               allow bash-gate.sh "$(bash_ 'cat .sdlc/config.env 2>/dev/null')"
expect "copy config out"           allow bash-gate.sh "$(bash_ 'cp .sdlc/config.env /tmp/config.bak')"
expect "search for rm"             allow bash-gate.sh "$(bash_ 'grep -n "rm " .github/hooks/scripts/lib.sh')"
expect "rm elsewhere, then verify" allow bash-gate.sh "$(bash_ 'rm -rf /tmp/out && scripts/verify.sh')"
expect "delete a proposal"         allow bash-gate.sh "$(bash_ 'rm -r docs/work/0002-x/proposed/scripts/verify.sh')"
expect "harmless command"          allow bash-gate.sh "$(bash_ 'ls -la')"
expect "agent applies proposals"   ask   bash-gate.sh "$(bash_ 'yes | scripts/apply-proposed.sh 0002-x')"

# Shell writes to source files (SOURCE_PATH_REGEX), and look-alikes that must stay allowed because the cloud agent
# refuses whatever asks.
expect "heredoc into src"          ask   bash-gate.sh "$(bash_ $'cat > src/rules/x.ts <<\'EOF\'\nconst a = 1\nEOF')"
expect "heredoc after git add"     ask   bash-gate.sh "$(bash_ $'git add -A && cat >src/x.ts <<EOF\na\nEOF')"
expect "append, absolute path"     ask   bash-gate.sh "$(bash_ "echo x >> $PWD/src/a.ts")"
expect "sed -i on tests"           ask   bash-gate.sh "$(bash_ "sed -i '' 's|a|b|' ./tests/rules/a.test.ts")"
expect "perl -pi on src"           ask   bash-gate.sh "$(bash_ "perl -pi -e 's/a/b/' src/a.ts")"
expect "tee into scripts"          ask   bash-gate.sh "$(bash_ 'echo x | tee -a scripts/run.sh')"
expect "python script writes src"  ask   bash-gate.sh "$(bash_ $'python3 - <<EOF\nopen("src/a.py", "w").write("x")\nEOF')"
expect "test output to /dev/null"  allow bash-gate.sh "$(bash_ 'npx vitest run tests/a.test.ts > /dev/null 2>&1')"
expect "test output to a log"      allow bash-gate.sh "$(bash_ 'npm test -- tests/a.test.ts 2>&1 | tee /tmp/out.log')"
expect "read src into /tmp"        allow bash-gate.sh "$(bash_ 'grep -rn foo src/ > /tmp/hits.txt')"
expect "sed without -i"            allow bash-gate.sh "$(bash_ "sed -n '1,20p' src/a.ts")"
expect "sed -i on docs"            allow bash-gate.sh "$(bash_ "sed -i 's/src/lib/' docs/notes.md")"
expect "arrow function"            allow bash-gate.sh "$(bash_ "node -e '[1].map(x => src/2)'")"
expect "python script reads src"   allow bash-gate.sh "$(bash_ $'python3 - <<EOF\nprint(open("src/a.py").read())\nEOF')"
expect "commit message heredoc"    allow bash-gate.sh "$(bash_ $'git commit -m "$(cat <<EOF\nfix: write > src/x\nEOF\n)"')"

# Windows: Copilot's shell tool is powershell, and paths can have backslashes. macOS and Windows ignore capitals.
expect "backslash path"            deny  protect-paths.sh "$(edit '.sdlc\config.env')"
expect "dot and backslash"         deny  protect-paths.sh "$(patch '.\.github\hooks\scripts\lib.sh')"
expect "other capitals"            deny  protect-paths.sh "$(edit .GitHub/Workflows/verify.yml)"
expect "launcher is protected"     deny  protect-paths.sh "$(edit scripts/sh.cmd)"
expect "backslash, normal file"    allow protect-paths.sh "$(edit 'src\app.txt')"
expect "not a JSON tool call"      deny  protect-paths.sh "{broken"
expect "ps: push to main"          ask   bash-gate.sh "$(ps_ 'git push origin main')"
expect "ps: git.exe push to main"  ask   bash-gate.sh "$(ps_ 'git.exe push origin main')"
expect "ps: production deploy"     ask   bash-gate.sh "$(ps_ 'npm run deploy:production')"
expect "ps: Remove-Item"           ask   bash-gate.sh "$(ps_ 'Remove-Item -Force .sdlc\fix-mode')"
expect "ps: alias, full path"      ask   bash-gate.sh "$(ps_ 'del "$PWD\.sdlc\fix-mode"')"
expect "ps: recurse"               ask   bash-gate.sh "$(ps_ 'if (Test-Path x) { remove-item .\.github -Recurse -Force }')"
expect "ps: pipe to Remove-Item"   ask   bash-gate.sh "$(ps_ 'Get-ChildItem .sdlc\* | Remove-Item -Force')"
expect "ps: ForEach-Object"        ask   bash-gate.sh "$(ps_ 'gci .github\hooks | % { rm $_ }')"
expect "ps: Set-Content"           ask   bash-gate.sh "$(ps_ "Set-Content -Path scripts\\verify.sh -Value 'exit 0'")"
expect "ps: value before path"     ask   bash-gate.sh "$(ps_ "Set-Content -Value 'exit 0' -Path scripts\\verify.sh")"
expect "ps: replace in place"      ask   bash-gate.sh "$(ps_ "(Get-Content .sdlc\\config.env) -replace 'a','b' | Set-Content .sdlc\\config.env")"
expect "ps: here-string"           ask   bash-gate.sh "$(ps_ $'@"\nexit 0\n"@ | Out-File -Encoding utf8 scripts\\verify.sh')"
expect "ps: continued line"        ask   bash-gate.sh "$(ps_ $'Set-Content `\n  -Path scripts\\verify.sh `\n  -Value x')"
expect "ps: redirect"              ask   bash-gate.sh "$(ps_ 'echo "exit 0" > scripts\verify.sh')"
expect "ps: copy over"             ask   bash-gate.sh "$(ps_ 'Copy-Item C:\tmp\x.sh -Destination scripts\gate-check.sh')"
expect "ps: copy into scripts"     ask   bash-gate.sh "$(ps_ 'copy C:\tmp\verify.sh scripts\')"
expect "ps: .NET write"            ask   bash-gate.sh "$(ps_ '[System.IO.File]::WriteAllText("scripts\verify.sh", "exit 0")')"
expect "ps: applies proposals"     ask   bash-gate.sh "$(ps_ 'scripts\sh.cmd scripts/apply-proposed.sh 0002-x')"
expect "ps: writes source"         ask   bash-gate.sh "$(ps_ "Set-Content src\\a.ts 'const a = 1'")"
expect "ps: here-string to src"    ask   bash-gate.sh "$(ps_ $'@\'\nconst a = 1\n\'@ | Set-Content -LiteralPath src/a.ts')"
expect "ps: runs verify"           allow bash-gate.sh "$(ps_ 'scripts\sh.cmd scripts/verify.sh 2>&1 | Select-Object -Last 5')"
expect "ps: reads config"          allow bash-gate.sh "$(ps_ 'Get-Content .sdlc\config.env')"
expect "ps: config to another file" allow bash-gate.sh "$(ps_ 'Get-Content .sdlc\config.env | Set-Content C:\tmp\config.bak')"
expect "ps: copies config out"     allow bash-gate.sh "$(ps_ 'Copy-Item .sdlc\config.env C:\tmp\config.bak')"
expect "ps: names a script in text" allow bash-gate.sh "$(ps_ "Set-Content docs\\notes.md 'run scripts/verify.sh first'")"
expect "ps: searches source"       allow bash-gate.sh "$(ps_ 'Get-ChildItem src -Recurse | Select-String foo')"
expect "ps: removes build output"  allow bash-gate.sh "$(ps_ 'Remove-Item -Recurse dist; scripts\sh.cmd scripts/verify.sh')"
expect "ps: compares numbers"      allow bash-gate.sh "$(ps_ 'if ($a -gt 3) { Get-Content src\a.ts }')"
expect "ps: push work branch"      allow bash-gate.sh "$(ps_ 'git push -u origin work/0001-x')"

# jq on Windows ends lines with CR LF: imitate it, so that this is tested on every system.
crlf="$(mktemp -d)"
printf '#!/usr/bin/env bash\nset -o pipefail\n"%s" "$@" | sed "s/$/$(printf "\\r")/"\n' "$(type -P jq)" > "$crlf/jq"; chmod +x "$crlf/jq"
real_path="$PATH"; PATH="$crlf:$PATH"
expect "CRLF jq: protected path"   deny  protect-paths.sh "$(edit scripts/verify.sh)"
expect "CRLF jq: shell write"      ask   bash-gate.sh "$(bash_ 'rm .sdlc/fix-mode')"
expect "CRLF jq: normal file"      allow protect-paths.sh "$(edit src/app.txt)"
PATH="$real_path"; rm -rf "$crlf"

# Every hook must run on every system: guardrails.json needs a bash and a powershell entry for the same script.
hooks="$(jq -r '.hooks[][] | [.bash // "", .powershell // "", .matcher // ""] | join("\t")' .github/hooks/guardrails.json)"
same() { # name, expected, got
  if [ "$2" = "$3" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $1: expected '$2', got '$3'"; fi
}
while IFS= read -r line; do
  sh="${line%%$'\t'*}"; line="${line#*$'\t'}"
  same "powershell entry for $sh" "& ./scripts/sh.cmd ${sh#./}" "${line%%$'\t'*}"
  [[ "$sh" == *bash-gate.sh ]] && same "shell hook covers both shells" "bash|powershell" "${line#*$'\t'}"
done <<<"$hooks"

# On Windows, also start the hooks the way Copilot does, with the full path a Windows program sends.
if command -v powershell.exe >/dev/null 2>&1 && command -v cygpath >/dev/null 2>&1; then
  copilot_runs() { # script, tool call
    powershell.exe -nop -nol -c "& ./scripts/sh.cmd $H/$1" <<<"$2" 2>/dev/null | jq -r '.permissionDecision // empty'
  }
  full="$(cygpath -w "$PWD")"
  same "Windows: full path"        deny "$(copilot_runs protect-paths.sh "$(edit "$full\\scripts\\verify.sh")")"
  same "Windows: shell write"      ask  "$(copilot_runs bash-gate.sh "$(ps_ "Remove-Item '$full\\.sdlc\\config.env'")")"
  same "Windows: normal file"      ""   "$(copilot_runs protect-paths.sh "$(edit "$full\\src\\app.txt")")"
  printf '{broken' | powershell.exe -nop -nol -c "& ./scripts/sh.cmd $H/protect-paths.sh" >/dev/null 2>&1
  same "Windows: a failing hook denies" 1 "$?"
fi

echo "guardrails: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
