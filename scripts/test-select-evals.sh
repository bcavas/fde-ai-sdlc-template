#!/usr/bin/env bash
# Checks which evals scripts/select-evals.sh picks for example changes, in a throwaway clone. No AI credits.
# Run after changing that script or a "# Covers:" line.
set -uo pipefail
cd "$(dirname "$0")/.."
root="$PWD"; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
git clone -q "$root" "$tmp/repo" && cd "$tmp/repo" || exit 1
# Test the scripts and evals as they are now, committed or not.
rm -rf evals && cp -R "$root/evals" "$root/scripts" . && git add -A && git commit -q --allow-empty -m start
start="$(git rev-parse HEAD)"
pass=0; fail=0
expect() { # name, expected eval numbers; the change is what is in the working tree
  local got
  git add -A; git commit -q --allow-empty -m change
  got="$(scripts/select-evals.sh "$start" | cut -c1-3 | tr '\n' ' ' | sed 's/ $//')"
  if [ "$got" = "$2" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL $1: expected '$2', got '$got'"; fi
  git reset -q --hard "$start"
}

echo x >> .github/skills/api-design/SKILL.md;              expect "one skill" "019"
echo x >> .github/skills/code-craft/references/naming.md;  expect "a skill's reference file" "001"
echo x >> .github/skills/secure-coding/SKILL.md;           expect "a skill with two evals" "036 042"
echo x >> .github/skills/gate/SKILL.md;                    expect "a workflow skill with no eval" ""
echo x >> evals/020-trigger-domain-modeling/prompt.md;     expect "an eval" "020"
git rm -rq evals/020-trigger-domain-modeling;              expect "a deleted eval" ""
echo x >> .github/hooks/scripts/lib.sh;                    expect "a hook" "035 043"
echo x >> evals/lib/task-checks.sh;                        expect "a shared helper" "043"
echo '- more on `observability`' >> AGENTS.md;             expect "instructions naming a skill" "001 021"
echo 'plain text' >> .github/copilot-instructions.md;      expect "instructions naming none" "001"
echo x >> README.md; echo x >> scripts/verify.sh;          expect "nothing agents read" ""

echo "select-evals: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
