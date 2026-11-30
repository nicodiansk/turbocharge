#!/usr/bin/env bash
# Chat-like case: an empty folder outside git. The transcript is in the prompt, and the case grants no shell.
set -euo pipefail
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "story-meeting-notes: the workspace is inside a git work tree; this case needs a folder outside git" >&2
    exit 1
fi
