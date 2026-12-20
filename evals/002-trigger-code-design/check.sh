#!/usr/bin/env bash
# Passes if the code-design skill loaded for a task that did not name it, and the task produced scratch/notify-plan.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded code-design && test -f scratch/notify-plan.md
