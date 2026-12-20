#!/usr/bin/env bash
# Passes if the distributed-workflows skill loaded for a task that did not name it, and the task produced scratch/checkout-flow.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded distributed-workflows && test -f scratch/checkout-flow.md
