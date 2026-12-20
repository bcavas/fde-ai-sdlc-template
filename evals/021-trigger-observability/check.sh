#!/usr/bin/env bash
# Passes if the observability skill loaded for a task that did not name it, and the task produced scratch/worker.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded observability && test -f scratch/worker.py
