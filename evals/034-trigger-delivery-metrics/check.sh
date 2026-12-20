#!/usr/bin/env bash
# Passes if the delivery-metrics skill loaded for a task that did not name it, and the task produced scratch/delivery-report.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded delivery-metrics && test -f scratch/delivery-report.md
