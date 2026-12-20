#!/usr/bin/env bash
# Passes if the systems-thinking skill loaded for a task that did not name it, and the task produced scratch/why.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded systems-thinking && test -f scratch/why.md
