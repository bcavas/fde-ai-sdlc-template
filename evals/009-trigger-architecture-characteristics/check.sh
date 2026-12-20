#!/usr/bin/env bash
# Passes if the architecture-characteristics skill loaded for a task that did not name it, and the task produced scratch/nfr.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded architecture-characteristics && test -f scratch/nfr.md
