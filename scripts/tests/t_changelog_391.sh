#!/usr/bin/env bash
# ABOUTME: Asserts CHANGELOG.md has a [3.9.1] entry: README drops Cowork, the test that now refuses it,
# ABOUTME: the directory copy's share, no eval rerun, and no source-of-inspiration names.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
F="$PLUGIN_DIR/CHANGELOG.md"
assert_file "$F" || exit 1
grep -q "^## \[3\.9\.1\]" "$F" || { echo "    missing [3.9.1] entry"; exit 1; }
SECTION="$(mktemp)"; trap 'rm -f "$SECTION"' EXIT
awk '/^## \[3\.9\.1\]/{f=1; next} f && /^## \[/{exit} f' "$F" > "$SECTION"
rc=0
for p in '### Changed' 'Cowork' 'Where it works' 't_readme_where_it_works.sh' 't_changelog_391.sh' \
    'Directory copy' 'turbocharge@turbocharge' "evals weren't rerun" '### Upgrading'; do
    grep -qF -- "$p" "$SECTION" || { echo "    [3.9.1] section missing: $p"; rc=1; }
done
# Release Naming: name a release by what it does, never after the source of inspiration.
grep -qiE 'plugin-dev|skill-reviewer|superpowers' "$SECTION" && { echo "    [3.9.1] section names its source of inspiration"; rc=1; }
exit $rc
