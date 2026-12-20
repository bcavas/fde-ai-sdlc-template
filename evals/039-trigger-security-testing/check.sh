#!/usr/bin/env bash
# Passes if the security-testing skill loaded for a task that did not name it, and the task produced scratch/project-tests.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded security-testing && test -f scratch/project-tests.md
