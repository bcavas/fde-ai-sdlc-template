#!/usr/bin/env bash
# Passes if the deployment-models skill loaded for a task that did not name it, and the task produced scratch/hosting.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded deployment-models && test -f scratch/hosting.md
