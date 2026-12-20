#!/usr/bin/env bash
# Passes if the stakeholder-communication skill loaded for a task that did not name it, and the task produced scratch/cfo-note.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded stakeholder-communication && test -f scratch/cfo-note.md
