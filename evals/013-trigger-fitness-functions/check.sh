#!/usr/bin/env bash
# Passes if the fitness-functions skill loaded for a task that did not name it, and the task produced scratch/check_layers.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded fitness-functions && test -f scratch/check_layers.py
