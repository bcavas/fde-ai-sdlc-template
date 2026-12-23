#!/usr/bin/env bash
# The single "is it done?" check. Runs build, test and lint from .sdlc/config.env.
# Exits non-zero on the first failure. Healthy output ends with: VERIFY: PASS
set -uo pipefail
cd "$(dirname "$0")/.."
BUILD_CMD="" TEST_CMD="" LINT_CMD=""
# A line such as LINT_CMD=npm run lint (no quotes) runs a command instead of setting the variable.
check_settings() { # file: exits when the shell cannot load it
  bash -ec ". $1" && return 0
  echo "VERIFY: FAIL at $1 (one setting per line, with the value in quotes)"
  exit 1
}
if [ -f .sdlc/config.env ]; then
  check_settings .sdlc/config.env
  # shellcheck disable=SC1091
  . .sdlc/config.env
fi

# The template's own commands. Every project made from the template has a copy of that file, so it counts only where
# origin is the template itself; anywhere else a pass would say nothing about the project's own code.
if [ -f .sdlc/template-repo.env ]; then
  check_settings .sdlc/template-repo.env
  # shellcheck disable=SC1091
  template_repo="$(. .sdlc/template-repo.env; printf %s "${TEMPLATE_REPO:-}")"
  origin="$(git remote get-url origin 2>/dev/null)"; origin="${origin%.git}"
  if [ -n "$template_repo" ]; then
    # shellcheck disable=SC1091
    case "$origin" in
      */"$template_repo"|*:"$template_repo") . .sdlc/template-repo.env ;;
    esac
  fi
fi

ran=0
run_step() {
  local name="$1" cmd="$2"
  if [ -z "$cmd" ]; then
    echo "[$name] not configured (set $(printf %s "$name" | tr a-z A-Z)_CMD in .sdlc/config.env)"
    return 0
  fi
  echo "[$name] $cmd"
  if ! bash -c "$cmd"; then
    echo "VERIFY: FAIL at $name"
    exit 1
  fi
  ran=$((ran + 1))
}

run_step build "$BUILD_CMD"
run_step test "$TEST_CMD"
run_step lint "$LINT_CMD"

if [ "$ran" -eq 0 ]; then
  echo "VERIFY: NOT CONFIGURED (no commands set; this is not a pass)"
  exit 3
fi
echo "VERIFY: PASS ($ran step(s))"
