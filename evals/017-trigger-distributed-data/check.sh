#!/usr/bin/env bash
# Passes if the distributed-data skill loaded for a task that did not name it, and the task produced scratch/inventory.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded distributed-data && test -f scratch/inventory.md
