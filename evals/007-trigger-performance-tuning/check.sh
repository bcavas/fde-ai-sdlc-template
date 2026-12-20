#!/usr/bin/env bash
# Passes if the performance-tuning skill loaded for a task that did not name it, and the task produced scratch/dedupe.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded performance-tuning && test -f scratch/dedupe.py
