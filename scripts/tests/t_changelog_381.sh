#!/usr/bin/env bash
# ABOUTME: Asserts CHANGELOG.md has a [3.8.1] entry: the README's Where it works table drops the retired Cowork column
# ABOUTME: in both copies, the tests that followed it, the directory copy, and no source-of-inspiration names.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
F="$PLUGIN_DIR/CHANGELOG.md"
assert_file "$F" || exit 1
grep -q "^## \[3\.8\.1\]" "$F" || { echo "    missing [3.8.1] entry"; exit 1; }
SECTION="$(mktemp)"; trap 'rm -f "$SECTION"' EXIT
awk '/^## \[3\.8\.1\]/{f=1; next} f && /^## \[/{exit} f' "$F" > "$SECTION"
rc=0
for p in '### Changed' '### Upgrading' 'Cowork' 'Where it works' 'both the repo copy and the directory copy' \
    't_readme_where_it_works.sh' 't_no_plugin_settings.sh' 'Directory copy' 'turbocharge@turbocharge' \
    "The evals weren't rerun"; do
    grep -qF -- "$p" "$SECTION" || { echo "    [3.8.1] section missing: $p"; rc=1; }
done
# Release Naming: name a release by what it does, never after the source of inspiration.
grep -qiE 'plugin-dev|skill-reviewer' "$SECTION" && { echo "    [3.8.1] section names its source of inspiration"; rc=1; }
exit $rc
