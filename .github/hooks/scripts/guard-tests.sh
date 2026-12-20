#!/usr/bin/env bash
# preToolUse (file-writing tools): while .sdlc/fix-mode exists, test files are read-only.
. "$(dirname "$0")/lib.sh"
[ -f "$PROJECT_DIR/.sdlc/fix-mode" ] || exit 0
[ -z "$TEST_FILE_REGEX" ] && exit 0
while IFS= read -r rel; do
  if grep -Eq -- "$TEST_FILE_REGEX" <<<"$rel"; then
    deny "Blocked: fix mode is on (.sdlc/fix-mode exists), so test files are locked. Make the failing test pass by changing the code, not the test. If the test itself is wrong, stop and tell the engineer."
  fi
done < <(target_paths)
exit 0
