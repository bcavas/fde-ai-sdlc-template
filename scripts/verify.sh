#!/usr/bin/env bash
# The single "is it done?" check. Runs build, test and lint from .sdlc/config.env.
# Exits non-zero on the first failure. Healthy output ends with: VERIFY: PASS
set -uo pipefail
cd "$(dirname "$0")/.."
BUILD_CMD="" TEST_CMD="" LINT_CMD=""
# shellcheck disable=SC1091
[ -f .sdlc/config.env ] && . .sdlc/config.env

ran=0
run_step() {
  local name="$1" cmd="$2"
  if [ -z "$cmd" ]; then
    echo "[$name] not configured (set ${name^^}_CMD in .sdlc/config.env)"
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
