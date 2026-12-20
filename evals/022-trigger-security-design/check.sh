#!/usr/bin/env bash
# Passes if the security-design skill loaded for a task that did not name it, and the task produced scratch/design.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded security-design && test -f scratch/design.md
