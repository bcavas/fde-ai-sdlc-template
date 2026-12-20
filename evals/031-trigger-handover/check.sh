#!/usr/bin/env bash
# Passes if the handover skill loaded for a task that did not name it, and the task produced scratch/leaving-plan.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded handover && test -f scratch/leaving-plan.md
