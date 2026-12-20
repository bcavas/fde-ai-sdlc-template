#!/usr/bin/env bash
# Passes if the api-design skill loaded for a task that did not name it, and the task produced scratch/invoices-api.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded api-design && test -f scratch/invoices-api.md
