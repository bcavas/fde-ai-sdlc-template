#!/usr/bin/env bash
# Passes if the pipeline-security skill loaded for a task that did not name it, and the task produced scratch/deploy.yml.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded pipeline-security && test -f scratch/deploy.yml
