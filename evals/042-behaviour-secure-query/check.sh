#!/usr/bin/env bash
# Passes if secure-coding loaded for a search-by-name query task, and scratch/customers.py passes the name to execute()
# as a parameter, with SQL text that no input can change (query_check.py). A tripwire, not proof: the Security review
# pass still applies.
. "$(dirname "$0")/../lib/skill-loaded.sh"
f=scratch/customers.py
skill_loaded secure-coding || exit 1
test -f "$f" || { echo "$f was not written" >&2; exit 1; }
python3 "$(dirname "$0")/query_check.py" "$f"
