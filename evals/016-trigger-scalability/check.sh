#!/usr/bin/env bash
# Passes if the scalability skill loaded for a task that did not name it, and the task produced scratch/scale.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded scalability && test -f scratch/scale.md
