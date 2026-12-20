#!/usr/bin/env bash
# Passes if the refactoring skill loaded for a task that did not name it, and the task produced scratch/report.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded refactoring && test -f scratch/report.py
