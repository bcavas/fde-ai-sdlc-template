#!/usr/bin/env bash
# Passes if the security-assumptions skill loaded for a task that did not name it, and the task produced scratch/refunds-notes.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded security-assumptions && test -f scratch/refunds-notes.md
