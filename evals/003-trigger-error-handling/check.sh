#!/usr/bin/env bash
# Passes if the error-handling skill loaded for a task that did not name it, and the task produced scratch/config_loader.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded error-handling && test -f scratch/config_loader.py
