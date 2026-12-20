#!/usr/bin/env bash
# Passes if the customer-discovery skill loaded for a task that did not name it, and the task produced scratch/discovery-plan.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded customer-discovery && test -f scratch/discovery-plan.md
