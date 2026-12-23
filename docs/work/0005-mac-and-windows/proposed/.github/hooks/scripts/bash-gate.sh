#!/usr/bin/env bash
# preToolUse (bash, and powershell on Windows): ask before pushing to protected branches, force pushing, deploying to
# production, or writing guardrail or source files from the shell. Under the cloud agent "ask" means "deny".
. "$(dirname "$0")/lib.sh"
cmd="$(shell_command)"
[ -z "$cmd" ] && exit 0

# 1. Production deploys. Production is deployed by the release workflow after Gate 5, never from an agent session.
if [ -n "$PROD_DEPLOY_REGEX" ] && grep -Eiq -- "$PROD_DEPLOY_REGEX" <<<"$cmd"; then
  ask "Release gate: this looks like a production deploy. Production is deployed by .github/workflows/release.yml after Gate 5 (security sign-off), not from an agent session."
fi

# 2. Pushes to protected branches, and any force push.
if grep -Eq '(^|[;&|[:space:]])git(\.exe)?[[:space:]]([^;&|]*[[:space:]])?push([[:space:]]|$)' <<<"$cmd"; then
  if grep -Eq -- '(--force|--force-with-lease|[[:space:]]-f([[:space:]]|$)|[[:space:]]\+)' <<<"$cmd"; then
    ask "Force push detected. This rewrites remote history. Approve only if you meant it."
  fi
  targets=""
  read -r -a words <<<"$(sed -E 's/.*git(\.exe)?[[:space:]]([^;&|]*[[:space:]])?push//; s/[;&|].*//' <<<"$cmd")"
  positional=()
  for w in "${words[@]:-}"; do [[ "$w" == -* || -z "$w" ]] || positional+=("$w"); done
  if [ "${#positional[@]}" -ge 2 ]; then
    for ref in "${positional[@]:1}"; do
      ref="${ref#+}"; ref="${ref##*:}"; ref="${ref#refs/heads/}"
      targets+="$ref "
    done
  else
    targets="$(git -C "$PROJECT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null)"
  fi
  for t in $targets; do
    if grep -Eq -- "$PROTECTED_BRANCHES_REGEX" <<<"$t"; then
      ask "Push to protected branch '$t'. Changes reach '$t' through a reviewed pull request; the branch ruleset will reject a direct push anyway."
    fi
  done
fi

[ "$TOOL_NAME" = powershell ] && cmd="$(plain_powershell "$cmd")"

# 3. Shell writes to guardrail files. Only what the command changes counts: running, reading or copying from one is fine.
# Folders that hold them count too (rm -rf .github). Proposals under docs/work/ are not guardrail files.
GUARDRAIL_REGEX='(^|/)(\.github/(hooks|workflows)(/|$)|\.github/CODEOWNERS$|\.github/?$|\.sdlc(/|$)|scripts/?$|scripts/(verify|gate-check|ci-gate|release-check|test-guardrails|test-gate-check|check-standalone|apply-settings|apply-proposed)\.sh$|scripts/sh\.cmd$|\.env(\.[^/]*)?$)'
# xargs, find -exec and for loops name their files elsewhere in the command, so for them any guardrail path counts.
indirect_targets() {
  grep -Eq '(xargs|-exec)[[:space:]]+(-[^[:space:]]+[[:space:]]+)*(rm|mv|cp|chmod|truncate|sed|perl)[[:space:]]|for[[:space:]].*[[:space:]]in[[:space:]].*[[:space:]](rm|mv|cp|chmod|truncate|sed|perl)[[:space:]]|find[[:space:]].*-delete' <<<"$1" || return 0
  tr -s '[:space:];|&' '\n' <<<"$1" | tr -d "\"'*" | sed 's#^\./##'
}
hit="$( { shell_write_targets "$cmd"; file_command_targets "$cmd"; inline_script_paths "$cmd"; indirect_targets "$cmd"; powershell_targets change "$cmd"; } \
  | grep -Eiv '^docs/work/' | grep -Eim1 -- "$GUARDRAIL_REGEX")"
if [ -n "$hit" ]; then
  ask "This shell command changes $hit, a guardrail file (.github/hooks, .github/workflows, CODEOWNERS, .sdlc/, the check scripts or .env). Approve only if you intended that."
fi

# 4. Applying proposed guardrail changes is a person's step (scripts/apply-proposed.sh).
if grep -Eq '(^|[;&|[:space:]/])apply-proposed\.sh([[:space:]]|$)' <<<"$cmd" && ! grep -Eiq '^[[:space:]]*(cat|less|head|grep|git|type|gc|get-content|sls|select-string)[[:space:]]' <<<"$cmd"; then
  ask "scripts/apply-proposed.sh changes protected guardrail files. A person runs it, after reading the diff it shows."
fi

# 5. Shell writes to source files, which skip the hooks on the edit tools (secret scan, test lock, formatter).
if [ -n "$SOURCE_PATH_REGEX" ]; then
  hit="$( { shell_write_targets "$cmd"; inline_script_paths "$cmd"; powershell_targets write "$cmd"; } | grep -Em1 -- "$SOURCE_PATH_REGEX")"
  if [ -n "$hit" ]; then
    ask "This shell command writes $hit, a source file. Use the edit or create tool instead, so the secret, test-lock and format hooks run. Approve only if those tools cannot do it."
  fi
fi
exit 0
