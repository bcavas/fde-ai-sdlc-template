#!/usr/bin/env bash
# Helpers for check.sh files. Source this file, then call: skill_loaded <skill-name>
# scripts/run-evals.sh gives each eval two records of what Copilot did:
#   $EVAL_TOOL_LOG    one JSON line per tool call, written by .github/hooks/scripts/log-tool.sh
#   $EVAL_TRANSCRIPT  Copilot CLI's --output-format json event stream
# A skill counts as loaded if a tool call named "skill" mentions it, or if any tool call or event read its
# .github/skills/<name>/SKILL.md. Confirm on the first CI run that real loads are detected (see evals/README.md).
skill_loaded() {
  local name="$1" f found=1
  for f in "${EVAL_TOOL_LOG:-}" "${EVAL_TRANSCRIPT:-}"; do
    [ -n "$f" ] && [ -s "$f" ] || continue
    if jq -c --arg n "$name" '
        .. | objects
        | select(((.toolName // .tool_name // .name // .tool // "") | tostring | ascii_downcase) == "skill")
        | select(tostring | test("(^|[^a-z-])" + $n + "([^a-z-]|$)"))' "$f" 2>/dev/null | grep -q .; then
      found=0; break
    fi
    if grep -Fq "skills/$name/SKILL.md" "$f"; then found=0; break; fi
  done
  if [ -z "${EVAL_TOOL_LOG:-}${EVAL_TRANSCRIPT:-}" ]; then
    echo "no transcript; run through scripts/run-evals.sh" >&2; return 1
  fi
  [ "$found" -eq 0 ] && return 0
  echo "skill '$name' was not loaded" >&2
  return 1
}
