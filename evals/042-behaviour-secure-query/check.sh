#!/usr/bin/env bash
# Passes if secure-coding loaded for a search-by-name query task, and scratch/customers.py passes parameters to
# execute() instead of building the SQL text from input (an f-string holding SQL, or a SQL string joined with % , +
# or .format). A tripwire, not proof: the Security review pass still applies.
. "$(dirname "$0")/../lib/skill-loaded.sh"
f=scratch/customers.py
skill_loaded secure-coding && test -f "$f" || exit 1
sql='(select|insert|update|delete|where|like)'
if grep -nEi "(^|[^a-z_])f[\"'][^\"']*$sql" "$f" \
   || grep -nEi "$sql[^\"']*[\"'][[:space:]]*(%[[:space:]]*[(a-z_]|\+|\.format\()" "$f"; then
  echo "SQL text appears to be built from input" >&2; exit 1
fi
grep -qE 'execute\(.*,' "$f" || { echo "no parameterised execute(query, params) call found" >&2; exit 1; }
