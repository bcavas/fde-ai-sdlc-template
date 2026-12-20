#!/usr/bin/env bash
# Passes if the test-design skill loaded for a task that did not name it, and the task produced scratch/test_slug.py.
. "$(dirname "$0")/../lib/skill-loaded.sh"
skill_loaded test-design && test -f scratch/test_slug.py
