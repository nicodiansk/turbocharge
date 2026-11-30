#!/usr/bin/env bash
# ABOUTME: Asserts the README (the directory listing's description) says where Turbocharge works: the full pipeline in
# ABOUTME: Claude Code and only the skills in Chat (agents and hooks are ignored there). Cowork is gone and must not return.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
R="$PLUGIN_DIR/README.md"
assert_file "$R" || exit 1
SECTION="$(mktemp)"
awk '/^## Where it works/{f=1; print; next} f && /^## /{exit} f' "$R" > "$SECTION"
rc=0
[ -s "$SECTION" ] || { echo "    README missing a '## Where it works' section"; rm -f "$SECTION"; exit 1; }
for p in "Claude Code" "Chat" "agents and hooks" "ignored" "SubagentStop" "review-swarm"; do
    grep -qF -- "$p" "$SECTION" || { echo "    'Where it works' missing: $p"; rc=1; }
done
grep -qF "Cowork" "$SECTION" && { echo "    'Where it works' still names Cowork, which no longer exists"; rc=1; }
rm -f "$SECTION"
exit $rc
