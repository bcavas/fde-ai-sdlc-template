#!/usr/bin/env bash
# Fails on things that work on one operating system and break on another, so the template keeps working on macOS,
# Windows (Git Bash) and Linux. No AI credits. .github/workflows/os-tests.yml runs the scripts on the real systems.
# Checks: commands and options that macOS or Git Bash lack; CRLF line endings; scripts that are not executable;
# file names that Windows cannot store.
set -uo pipefail
cd "$(dirname "$0")/.."
git ls-files --error-unmatch scripts/check-portable.sh >/dev/null || { echo "CHECK-PORTABLE: FAIL (needs git and a Git repository)"; exit 1; }
fail=0
problem() { # what is wrong, the places
  [ -z "$2" ] && return
  echo "FAIL $1:"; sed 's/^/  /' <<<"$2"; fail=1
}

# Whole-line comments don't count. Left out: this file, which lists the commands, and test-guardrails.sh, which holds
# example commands as text.
MISSING='(^|[;&|({]|\$\(|[[:space:]](do|then|else|if|exec)[[:space:]])[[:space:]]*(timeout|gtimeout|mapfile|readarray|realpath|tac|sha256sum|md5sum|setsid|flock)[[:space:]]'
OPTIONS='(sed[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-i|grep[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-[a-zA-Z]*P|date[[:space:]]+-d|readlink[[:space:]]+-f|stat[[:space:]]+-c|xargs[[:space:]]+-r|sort[[:space:]]+-V|-printf[[:space:]]|(declare|local)[[:space:]]+-[Ag]|\$\{[A-Za-z_]+(,,|\^\^)|&>>|\|&[[:space:]])'
problem "not available on every system (macOS has Bash 3.2 and BSD tools)" \
  "$(git grep -nE -e "$MISSING" -e "$OPTIONS" -- 'scripts/*.sh' '.github/hooks/scripts/*.sh' \
      ':!scripts/check-portable.sh' ':!scripts/test-guardrails.sh' | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#')"

problem "CRLF line endings, which Bash cannot read (check .gitattributes, then save the file with LF)" \
  "$(git ls-files --eol -- '*.sh' .sdlc | grep -E 'w/(crlf|mixed)')"

problem "not executable (fix with: git add --chmod=+x <file>)" \
  "$(git ls-files -s -- 'scripts/*.sh' '.github/hooks/scripts/*.sh' | grep -v '^100755' | cut -f2)"

problem "file name Windows cannot store" \
  "$(git ls-files | grep -E '[<>:"|?*\\]|[. ](/|$)|(^|/)(con|prn|aux|nul|com[0-9]|lpt[0-9])(\.[^/]*)?(/|$)')"
problem "file names that differ only in capitals, which macOS and Windows treat as one file" \
  "$(git ls-files | tr '[:upper:]' '[:lower:]' | sort | uniq -d)"

if [ "$fail" -eq 0 ]; then echo "CHECK-PORTABLE: PASS"; else echo "CHECK-PORTABLE: FAIL"; exit 1; fi
