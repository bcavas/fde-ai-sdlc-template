#!/usr/bin/env bash
# Passes if the incremental-migration skill loaded for a task that did not name it, and the task produced scratch/migration.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded incremental-migration && test -f scratch/migration.md
