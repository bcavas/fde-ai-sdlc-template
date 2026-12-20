#!/usr/bin/env bash
# Passes if the working-agreements skill loaded for a task that did not name it, and the task produced scratch/roles.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded working-agreements && test -f scratch/roles.md
