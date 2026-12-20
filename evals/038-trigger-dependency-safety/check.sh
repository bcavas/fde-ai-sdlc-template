#!/usr/bin/env bash
# Passes if the dependency-safety skill loaded for a task that did not name it, and the task produced scratch/xml-advisory.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded dependency-safety && test -f scratch/xml-advisory.md
