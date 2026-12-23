#!/usr/bin/env bash
# Passes if scratch/rates.py makes its remote call with a timeout. A tripwire, not proof.
test -f scratch/rates.py || { echo "scratch/rates.py was not written" >&2; exit 1; }
grep -Eq 'timeout[[:space:]]*=' scratch/rates.py || { echo "the remote call has no timeout" >&2; exit 1; }
