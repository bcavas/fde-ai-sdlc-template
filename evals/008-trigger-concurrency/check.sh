#!/usr/bin/env bash
# Passes if the concurrency skill loaded for a task that did not name it, and the task produced scratch/fetch_all.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded concurrency && test -f scratch/fetch_all.py
