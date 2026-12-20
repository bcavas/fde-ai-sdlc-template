#!/usr/bin/env bash
# Passes if the architecture-decisions skill loaded for a task that did not name it, and the task produced scratch/decision.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded architecture-decisions && test -f scratch/decision.md
