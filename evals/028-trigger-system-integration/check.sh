#!/usr/bin/env bash
# Passes if the system-integration skill loaded for a task that did not name it, and the task produced scratch/integration.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded system-integration && test -f scratch/integration.md
