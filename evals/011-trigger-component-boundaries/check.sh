#!/usr/bin/env bash
# Passes if the component-boundaries skill loaded for a task that did not name it, and the task produced scratch/modules.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded component-boundaries && test -f scratch/modules.md
