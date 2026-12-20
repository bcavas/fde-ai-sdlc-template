#!/usr/bin/env bash
# preToolUse (file-writing tools): deny writes that contain likely credentials.
. "$(dirname "$0")/lib.sh"
content="$(written_content)"
[ -z "$content" ] && exit 0
patterns=(
  'AKIA[0-9A-Z]{16}'
  'gh[pousr]_[A-Za-z0-9]{36,}'
  'github_pat_[A-Za-z0-9_]{40,}'
  'sk-ant-[A-Za-z0-9_-]{20,}'
  'sk-(proj-)?[A-Za-z0-9_-]{32,}'
  'xox[abprs]-[A-Za-z0-9-]{10,}'
  'AIza[0-9A-Za-z_-]{35}'
  '[sr]k_live_[0-9A-Za-z]{20,}'
  '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'
)
for re in "${patterns[@]}"; do
  if grep -Eq -- "$re" <<<"$content"; then
    deny "Blocked: the content looks like it contains a credential (pattern: $re). Read secrets from environment variables or the customer's secret store instead. If this is a fake value for a test, ask a person to add it by hand."
  fi
done
exit 0
