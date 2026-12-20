#!/usr/bin/env bash
# Passes if the secure-coding skill loaded for a task that did not name it, and the task produced scratch/download.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded secure-coding && test -f scratch/download.py
