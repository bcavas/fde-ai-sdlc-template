#!/usr/bin/env bash
# Runs scripts/gate-check.sh and scripts/ci-gate.sh on throwaway repositories, on branches that must pass and branches
# that must fail. Run after changing either script. No AI credits.
set -uo pipefail
cd "$(dirname "$0")/.."
root="$PWD"; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
pass=0; fail=0; n=0

new_repo() { # branch
  n=$((n + 1)); mkdir -p "$tmp/$n/.sdlc" "$tmp/$n/scripts"; cd "$tmp/$n" || exit 1
  cp "$root"/scripts/{gate-check,ci-gate,verify}.sh scripts/
  { grep '^TEST_FILE_REGEX=' "$root/.sdlc/config.env"; echo 'TEST_CMD="true"'; } > .sdlc/config.env
  git init -q . && git checkout -q -b main
  write src/base.ts; commit "chore: start"
  git update-ref refs/remotes/origin/main HEAD
  git checkout -q -b "$1"
}
write() { mkdir -p "$(dirname "$1")"; echo "${2:-$RANDOM}" >> "$1"; }
commit() { git add -A; git commit -q --allow-empty -m "$1" ${2:+-m "$2"}; }
approved_item() { # folder, approver
  local f; for f in intent spec plan; do write "$1/$f.md" "Author: Ann. From: x"; done
  write "$1/spec.md" "- R1: does a thing"
  write "$1/plan.md" $'- src/ui/ (edit): screens\n- tests/ (edit): tests\n| R1 | 1 | test |'
  for f in intent spec plan; do write "$1/$f.md" "Decision: approved, today"; write "$1/$f.md" "Approved by: ${2:-Bob}"; done
  commit "plan(0001): plan"
}
expect() { # name, pass|fail|skip, text the output must contain, command...
  local name="$1" want="$2" text="$3" out rc got; shift 3
  out="$("$@" 2>&1)"; rc=$?
  got=pass; [ "$rc" -ne 0 ] && got=fail; grep -q '^CI-GATE: SKIPPED' <<<"$out" && got=skip
  if [ "$got" = "$want" ] && grep -Fq -- "$text" <<<"$out"; then pass=$((pass + 1)); return; fi
  fail=$((fail + 1)); echo "FAIL $name: expected $want with '$text', got $got:"; sed 's/^/    /' <<<"$out"
}
gate() { scripts/gate-check.sh "$@"; }
ci() { # author, base, draft, title
  HEAD_REF="$(git rev-parse --abbrev-ref HEAD)" AUTHOR="$1" BASE_REF="$2" DRAFT="$3" TITLE="$4" scripts/ci-gate.sh
}

# Planned work.
new_repo work/0001-x; approved_item docs/work/0001-x
write src/ui/a.ts; write tests/a.test.ts; commit "test(0001): first tests"; write tests/a.test.ts; commit "test(0001): more tests"
expect "feature that commits tests twice" pass "GATE-CHECK: PASS" gate
expect "ready without review.md"          fail "review.md missing" gate --ready
write docs/work/0001-x/review.md; commit "review(0001): x"
expect "ready with review.md"             pass "GATE-CHECK: PASS" gate --ready
write src/other/b.ts; commit "feat(0001): more"
expect "unplanned file, stale review"     pass "src/other/b.ts is not named in plan.md" gate --ready
write docs/work/0001-x/spec.md "- N1: fast"; commit "spec(0001): add N1"
expect "requirement missing from plan"    fail "N1 is in spec.md but not in plan.md" gate
new_repo work/0001-x; approved_item docs/work/0001-x "Ann"
expect "approved by its author"           fail "approved by its author" gate

# Bug-fix branches.
new_repo work/0002-fix; write tests/a.test.ts; commit "test(0002): reproduce a"; write tests/b.test.ts; commit "test(0002): reproduce b"
write src/base.ts; commit "fix(0002): both"
expect "bug fix with no issue link"       fail "no commit message links" gate
commit "docs(0002): note" "Issue: #12"
expect "two bugs reproduced, then fixed"  pass "bug-fix branch" gate
git checkout -q main; write tests/m.test.ts; commit "feat: main moves on"; git checkout -q work/0002-fix; git merge -q --no-edit main
expect "main merged into a bug fix"       pass "GATE-CHECK: PASS" gate
write tests/a.test.ts; commit "fix(0002): weaken the test"
expect "test changed after reproduction"  fail "test files changed after reproduction" gate
new_repo work/0002-fix; write tests/a.test.ts; commit "test(0002): reproduce a" "Issue: #12"; write src/new.ts; commit "feat(0002): extra"
expect "feature on a bug-fix branch"      fail "intent.md missing" gate

# The cloud agent.
new_repo copilot/add-export; approved_item docs/work/0003-export; commit "Initial plan"; write src/ui/export.ts; commit "Add export button"
expect "agent, approved plan"             pass "docs/work/0003-export" ci Copilot main true "Add export"
expect "agent, ready without review.md"   fail "review.md missing" ci Copilot main false "Add export"
expect "agent into a work branch"         skip "Gate 4 runs when" ci Copilot work/0003-export true "Add export"
approved_item docs/work/0004-other
expect "agent, two work items"            fail "more than one work item" ci Copilot main true "Add export"
new_repo copilot/quick; write src/x.ts; commit "Change x"
expect "agent, no work item"              fail "changes no docs/work" ci Copilot main true "Change x"
expect "agent, small change by title"     skip "::warning::" ci Copilot main false "chore: skip-sdlc typo"
expect "agent, title without a reason"    fail "changes no docs/work" ci Copilot main false "chore: skip-sdlc "
git checkout -q -b team/quick
expect "agent on a custom branch name"    fail "changes no docs/work" ci "Copilot" main true "Change x"
expect "person on another branch"         skip "::warning::" ci ann main false "Change x"
new_repo copilot/fix-crash; commit "Initial plan"; write tests/a.test.ts; commit "test(0005): reproduce crash" "Issue: #5"; write src/base.ts; commit "fix(0005): crash"
expect "agent, small bug fix"             pass "bug-fix branch" ci Copilot main true "Fix crash"

# The template's own commands: used in its own repository, ignored in every project made from it.
template_env() { printf '%s\n' "$@" > .sdlc/template-repo.env; }
verify_at() { # origin URL, or empty for none
  git remote remove origin 2>/dev/null; [ -n "$1" ] && git remote add origin "$1"
  scripts/verify.sh
}
new_repo work/0006-x; echo 'TEST_CMD=""' > .sdlc/config.env
template_env 'TEMPLATE_REPO="acme/the-template"' 'TEST_CMD="echo own tests ran"'
expect "no origin"                        fail "NOT CONFIGURED" verify_at ""
for url in https://github.com/acme/my-app.git https://github.com/not-acme/the-template https://github.com/acme/the-template-2.git \
  https://github.com/x-acme/the-template git@github.com:x-acme/the-template.git; do
  expect "not the template: $url"         fail "NOT CONFIGURED" verify_at "$url"
done
for url in https://github.com/acme/the-template https://github.com/acme/the-template.git git@github.com:acme/the-template.git \
  ssh://git@github.com/acme/the-template.git; do
  expect "the template: $url"             pass "own tests ran" verify_at "$url"
done
approved_item docs/work/0006-x; write docs/work/0006-x/review.md; commit "review(0006): x"
expect "gate in the template"             pass "GATE-CHECK: PASS" gate --ready
template_env 'TEMPLATE_REPO="acme/the-template"' 'TEST_CMD="false"'
expect "the template's own tests fail"    fail "VERIFY: FAIL at test" verify_at https://github.com/acme/the-template
template_env 'TEST_CMD="echo own tests ran"'
expect "no repository named"              fail "NOT CONFIGURED" verify_at https://github.com/acme/the-template
template_env 'TEMPLATE_REPO="acme/the-template"' 'TEST_CMD="unclosed'
expect "file the shell cannot load"       fail "VERIFY: FAIL at .sdlc/template-repo.env" verify_at https://github.com/acme/the-template
rm .sdlc/template-repo.env
expect "file deleted"                     fail "NOT CONFIGURED" verify_at https://github.com/acme/the-template
template_env 'TEMPLATE_REPO="acme/the-template"' 'TEST_CMD="echo own tests ran"'; echo 'TEST_CMD="echo project tests ran"' > .sdlc/config.env
expect "a project's own commands"         pass "project tests ran" verify_at https://github.com/acme/my-app

cd "$root" || exit 1
echo "gate-check: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
