#!/usr/bin/env bash
# preToolUse (bash): ask before pushing to protected branches, force pushing, deploying to production,
# or writing guardrail or source files from the shell. Under the cloud agent "ask" means "deny".
. "$(dirname "$0")/lib.sh"
cmd="$(shell_command)"
[ -z "$cmd" ] && exit 0

# 1. Production deploys. Production is deployed by the release workflow after Gate 5, never from an agent session.
if [ -n "$PROD_DEPLOY_REGEX" ] && grep -Eiq -- "$PROD_DEPLOY_REGEX" <<<"$cmd"; then
  ask "Release gate: this looks like a production deploy. Production is deployed by .github/workflows/release.yml after Gate 5 (security sign-off), not from an agent session."
fi

# 2. Pushes to protected branches, and any force push.
if grep -Eq '(^|[;&|[:space:]])git[[:space:]]([^;&|]*[[:space:]])?push([[:space:]]|$)' <<<"$cmd"; then
  if grep -Eq -- '(--force|--force-with-lease|[[:space:]]-f([[:space:]]|$)|[[:space:]]\+)' <<<"$cmd"; then
    ask "Force push detected. This rewrites remote history. Approve only if you meant it."
  fi
  targets=""
  read -r -a words <<<"$(sed -E 's/.*git[[:space:]]([^;&|]*[[:space:]])?push//; s/[;&|].*//' <<<"$cmd")"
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

# 3. Shell writes to guardrail files.
if grep -Eq -- '(>|sed[[:space:]]+-i|perl[[:space:]]+-[a-z]*i|tee|(^|[[:space:]])(rm|mv|cp|chmod|truncate|ln)[[:space:]])' <<<"$cmd" \
   && grep -Eq -- '(\.github/hooks|\.github/workflows|\.github/CODEOWNERS|\.sdlc/|scripts/(verify|gate-check|release-check|test-guardrails|check-standalone|apply-proposed)\.sh|(^|[[:space:]/])\.env)' <<<"$cmd"; then
  ask "This shell command may change guardrail files (.github/hooks, .github/workflows, CODEOWNERS, .sdlc/, the check scripts or .env). Approve only if you intended that."
fi

# 4. Applying proposed guardrail changes is a person's step (scripts/apply-proposed.sh).
if grep -Eq '(^|[;&|[:space:]/])apply-proposed\.sh([[:space:]]|$)' <<<"$cmd" && ! grep -Eq '^[[:space:]]*(cat|less|head|grep|git)[[:space:]]' <<<"$cmd"; then
  ask "scripts/apply-proposed.sh changes protected guardrail files. A person runs it, after reading the diff it shows."
fi

# 5. Shell writes to source files, which skip the hooks on the edit tools (secret scan, test lock, formatter).
if [ -n "$SOURCE_PATH_REGEX" ]; then
  hit="$( { shell_write_targets "$cmd"; inline_script_paths "$cmd"; } | grep -Em1 -- "$SOURCE_PATH_REGEX")"
  if [ -n "$hit" ]; then
    ask "This shell command writes $hit, a source file. Use the edit or create tool instead, so the secret, test-lock and format hooks run. Approve only if those tools cannot do it."
  fi
fi
exit 0
