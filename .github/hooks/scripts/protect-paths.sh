#!/usr/bin/env bash
# preToolUse (file-writing tools): deny edits to paths listed in .sdlc/protected-paths.
. "$(dirname "$0")/lib.sh"
list="$PROJECT_DIR/.sdlc/protected-paths"
[ -f "$list" ] || exit 0
while IFS= read -r rel; do
  base="$(basename "$rel")"
  while IFS= read -r glob || [ -n "$glob" ]; do
    glob="${glob%%#*}"; glob="$(echo "$glob" | xargs)"
    [ -z "$glob" ] && continue
    # shellcheck disable=SC2053
    if [[ "$rel" == $glob ]] || { [[ "$glob" != */* ]] && [[ "$base" == $glob ]]; }; then
      deny "Blocked: $rel is a protected path (matches '$glob' in .sdlc/protected-paths). Ask a person to make this change by hand in a pull request, and explain what to change and why."
    fi
  done < "$list"
done < <(target_paths)
exit 0
