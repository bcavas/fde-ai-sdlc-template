#!/usr/bin/env bash
# Passes if the distributed-resilience skill loaded for a task that did not name it, and the task produced scratch/charge.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded distributed-resilience && test -f scratch/charge.py
