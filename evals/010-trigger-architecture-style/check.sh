#!/usr/bin/env bash
# Passes if the architecture-style skill loaded for a task that did not name it, and the task produced scratch/style.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded architecture-style && test -f scratch/style.md
