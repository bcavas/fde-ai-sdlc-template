#!/usr/bin/env bash
# postToolUse (file-writing tools): run FORMAT_CMD on each edited file, if one is configured. Never blocks.
. "$(dirname "$0")/lib.sh"
[ -z "$FORMAT_CMD" ] && exit 0
while IFS= read -r rel; do
  [ -f "$PROJECT_DIR/$rel" ] || continue
  c="${FORMAT_CMD//\{file\}/$(printf '%q' "$rel")}"
  (cd "$PROJECT_DIR" && bash -c "$c") >/dev/null 2>&1 || echo "Formatter failed on $rel (non-blocking)." >&2
done < <(target_paths)
exit 0
