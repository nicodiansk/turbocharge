#!/usr/bin/env bash
# Chat-like case: an empty folder outside git. The transcript is in the prompt, and the case grants no shell.
set -euo pipefail
# The eval sandbox keeps an empty git repo at HOME, above the workspace; story treats that as no repo too.
top="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "$top" ] && [ "$top" != "$(cd "$HOME" && pwd -P)" ]; then
    echo "story-meeting-notes: the workspace is inside a git work tree; this case needs a folder outside git" >&2
    exit 1
fi
