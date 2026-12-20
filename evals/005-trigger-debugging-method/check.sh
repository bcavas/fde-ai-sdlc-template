#!/usr/bin/env bash
# Passes if the debugging-method skill loaded for a task that did not name it, and the task produced scratch/stats.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded debugging-method && test -f scratch/stats.py
