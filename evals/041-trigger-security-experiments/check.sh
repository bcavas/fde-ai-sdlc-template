#!/usr/bin/env bash
# Passes if the security-experiments skill loaded for a task that did not name it, and the task produced scratch/credential-proof.md.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded security-experiments && test -f scratch/credential-proof.md
