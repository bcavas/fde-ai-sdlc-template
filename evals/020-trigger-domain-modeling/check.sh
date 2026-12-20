#!/usr/bin/env bash
# Passes if the domain-modeling skill loaded for a task that did not name it, and the task produced scratch/model.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded domain-modeling && test -f scratch/model.md
