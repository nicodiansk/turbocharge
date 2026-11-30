#!/usr/bin/env bash
# ABOUTME: Asserts README's Measured section carries each family's row verbatim from the newest eval summary that has
# ABOUTME: that family, and explains them. 3.9.0 measured only story, so the other rows still come from 3.8.0.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
R="$PLUGIN_DIR/README.md"
assert_file "$R" || exit 1
# Plain-version summaries only, newest first: a labelled run (3.4.0-single.md, a sizing run) is not a release baseline.
SUMS=$(ls "$PLUGIN_DIR"/evals/summary/*.md 2>/dev/null | grep -E '/[0-9]+\.[0-9]+\.[0-9]+\.md$' | sort -rV)
[ -n "$SUMS" ] || { echo "    no evals/summary/*.md to publish"; exit 1; }
SECTION="$(awk '{ sub(/\r$/, "") } /^## Measured/ { f=1; print; next } f && /^## / { exit } f' "$R")"
[ -n "$SECTION" ] || { echo "    README missing a '## Measured' section"; exit 1; }
rows=0
for fam in trigger defects planning triage story; do
    row=""; from=""
    while IFS= read -r s; do
        row="$(tr -d '\r' < "$s" | grep -E "^\| $fam \|" | head -1)"
        [ -n "$row" ] && { from="$(basename "$s")"; break; }
    done <<EOF
$SUMS
EOF
    [ -n "$row" ] || continue
    rows=$((rows+1))
    printf '%s\n' "$SECTION" | grep -qxF -- "$row" || { echo "    Measured section lacks the $fam row from $from: $row"; exit 1; }
done
[ "$rows" -gt 0 ] || { echo "    no summary has a family row"; exit 1; }
for p in 'WITH' 'W/OUT' 'Δ' 'Fired' 'scripts/eval.sh' 'never runs in your sessions' 'runs per arm' 'Sample:' \
    '**Story** (3 cases, measured on 3.9.0)' 'no W/OUT arm' 'measured on 3.8.0'; do
    printf '%s\n' "$SECTION" | grep -qF -- "$p" || { echo "    Measured section missing: $p"; exit 1; }
done
printf '%s\n' "$SECTION" | grep -qF 'TBD' && { echo "    Measured section still says TBD"; exit 1; }
exit 0
