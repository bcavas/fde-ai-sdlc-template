#!/usr/bin/env bash
# Passes if the release-safety skill loaded for a task that did not name it, and the task produced scratch/rollout.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded release-safety && test -f scratch/rollout.md
