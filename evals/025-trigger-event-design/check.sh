#!/usr/bin/env bash
# Passes if the event-design skill loaded for a task that did not name it, and the task produced scratch/order-messages.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded event-design && test -f scratch/order-messages.md
