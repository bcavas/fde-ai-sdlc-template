#!/usr/bin/env bash
# Passes if the productize-learnings skill loaded for a task that did not name it, and the task produced scratch/connector-note.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded productize-learnings && test -f scratch/connector-note.md
