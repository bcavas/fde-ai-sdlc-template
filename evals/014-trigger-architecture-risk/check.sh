#!/usr/bin/env bash
# Passes if the architecture-risk skill loaded for a task that did not name it, and the task produced scratch/risks.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded architecture-risk && test -f scratch/risks.md
