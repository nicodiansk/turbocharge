#!/usr/bin/env bash
# ABOUTME: Asserts CHANGELOG.md has a [3.9.0] entry: stories that cite their source, reply mode outside git, the input's
# ABOUTME: language, no points, open questions and the ticket export, the story evals, and no source-of-inspiration names.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
F="$PLUGIN_DIR/CHANGELOG.md"
assert_file "$F" || exit 1
grep -q "^## \[3\.9\.0\]" "$F" || { echo "    missing [3.9.0] entry"; exit 1; }
SECTION="$(mktemp)"; trap 'rm -f "$SECTION"' EXIT
awk '/^## \[3\.9\.0\]/{f=1; next} f && /^## \[/{exit} f' "$F" > "$SECTION"
rc=0
for p in 'Stories that cite their source' '### Added' '### Changed' '### Upgrading' \
    '`[TBD]`' 'git rev-parse --show-toplevel' 'home directory' 'dotfiles' '`git init`' 'story points' '`Estimate: [team]`' \
    'Open questions' 'Ticket export' '`new request`' 'Dato/Quando/Allora' \
    'story-meeting-notes' 'story-client-email' 'story-prd' '`no-repo`' 'evals/summary/3.9.0.md' 'name 3.8.0' 'TMPDIR' 'bubblewrap' 'task block' \
    'Directory copy' 'turbocharge@turbocharge' 't_changelog_390.sh' 't_story_register.sh' 't_readme_measured.sh'; do
    grep -qF -- "$p" "$SECTION" || { echo "    [3.9.0] section missing: $p"; rc=1; }
done
# Release Naming: name a release by what it does, never after the source of inspiration.
grep -qiE 'plugin-dev|skill-reviewer|superpowers' "$SECTION" && { echo "    [3.9.0] section names its source of inspiration"; rc=1; }
exit $rc
