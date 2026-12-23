#!/usr/bin/env bash
# Covers: evals/lib/skill-loaded.sh
# Passes if the code-craft skill loaded for a task that did not name it, and the task produced scratch/invoice_total.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded code-craft && test -f scratch/invoice_total.py
