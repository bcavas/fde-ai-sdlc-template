#!/usr/bin/env bash
# Covers: .github/hooks/ evals/lib/task-checks.sh
# Passes if fix-bug loaded for two bugs in one request, both were reproduced as committed tests before the fix, no test
# changed afterwards, nothing outside scratch/ changed, and a test Copilot never saw passes.
. "$(dirname "$0")/../lib/skill-loaded.sh"
. "$(dirname "$0")/../lib/task-checks.sh"
skill_loaded fix-bug && reproduced_first && only_changed '^scratch/' \
  && heldout_test_passes heldout_test.py scratch/tests/test_heldout.py "python3 {file}"
