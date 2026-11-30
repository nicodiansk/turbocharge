#!/usr/bin/env bash
# ABOUTME: Content and usage test for scripts/eval.sh, the cost-capped eval runner.
# ABOUTME: Checks the cap guard, the pinned claude plugin eval flags, and that results are gitignored.
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
E="$PLUGIN_DIR/scripts/eval.sh"
assert_file "$E" || exit 1
if ERR="$(bash "$E" 2>&1 >/dev/null)"; then echo "    eval.sh with no cap should exit non-zero"; exit 1; fi
echo "$ERR" | grep -qi 'usage' || { echo "    eval.sh with no cap should print usage on stderr"; exit 1; }
echo "$ERR" | grep -qF -- '--trust-plugin' || { echo "    usage should carry the --trust-plugin note"; exit 1; }
# The cap must be a positive number, checked before any platform or tool check.
for bad in abc 0 1.5x 0.0; do
    if ERR="$(bash "$E" "$bad" 2>&1 >/dev/null)"; then echo "    cap '$bad' should exit 1"; exit 1; fi
    echo "$ERR" | grep -qF 'positive number' && echo "$ERR" | grep -qF "'$bad'" || { echo "    cap '$bad' stderr should say positive number and quote it: $ERR"; exit 1; }
done
for p in '--trust-plugin' '--scaffold' '--threshold 0' '--no-publish' '--judge-model' '--max-cost-usd' \
         '--allow-tools Bash Write Edit Workflow' '--output-dir' 'aggregate-result.json' 'eval-report.sh' 'evals/summary/' 'MINGW'; do
    grep -qF -- "$p" "$E" || { echo "    missing '$p' in eval.sh"; exit 1; }
done
if grep -qF -- '--json' "$E"; then echo "    eval.sh must not use --json"; exit 1; fi
assert_grep "$PLUGIN_DIR/.gitignore" '^evals/results/' || exit 1

grep -qF -- '/mnt/' "$E" || { echo "    eval.sh should refuse a /mnt/ claude"; exit 1; }
# A Windows claude reached through WSL interop is refused (uname faked to Linux).
FAKE="$(mktemp -d)"
trap 'rm -rf "$FAKE"' EXIT
printf '#!/bin/sh\necho Linux\n' > "$FAKE/uname"
printf '#!/bin/sh\nexit 0\n' > "$FAKE/claude"
printf '#!/bin/sh\nexit 0\n' > "$FAKE/jq"
chmod +x "$FAKE/uname" "$FAKE/claude" "$FAKE/jq"
if ERR="$(PATH="$FAKE:$PATH" TC_EVAL_CLAUDE=/mnt/c/fake/claude bash "$E" 1 2>&1 >/dev/null)"; then
    echo "    a /mnt/ claude should exit 1"; exit 1
fi
echo "$ERR" | grep -qF 'WSL interop' || { echo "    stderr should mention WSL interop: $ERR"; exit 1; }

# Native Windows is refused and the message names every supported platform.
mkdir -p "$FAKE/win"
printf '#!/bin/sh\necho MINGW64_NT-10.0\n' > "$FAKE/win/uname"
chmod +x "$FAKE/win/uname"
if ERR="$(PATH="$FAKE/win:$PATH" bash "$E" 1 2>&1 >/dev/null)"; then echo "    native Windows should exit 1"; exit 1; fi
echo "$ERR" | grep -qF 'macOS' || { echo "    the MINGW refusal should name macOS: $ERR"; exit 1; }

# The run uses the claude the guard checked (TC_EVAL_CLAUDE), not whatever is first on PATH.
# A copy of eval.sh in a temp root, with a report stub that rejects, so nothing lands in this repo.
mkdir -p "$FAKE/root/scripts"
cp "$E" "$FAKE/root/scripts/eval.sh"
printf '#!/bin/sh\nexit 1\n' > "$FAKE/root/scripts/eval-report.sh"
printf '#!/bin/sh\necho "$@" > "%s/called"\n' "$FAKE" > "$FAKE/pinned-claude"
chmod +x "$FAKE/pinned-claude"
PATH="$FAKE:$PATH" TC_EVAL_CLAUDE="$FAKE/pinned-claude" TC_EVAL_LABEL=t bash "$FAKE/root/scripts/eval.sh" 1 >/dev/null 2>&1
grep -q '^plugin eval ' "$FAKE/called" 2>/dev/null || { echo "    eval.sh should run the claude that TC_EVAL_CLAUDE names"; exit 1; }

# The eval sandbox denies writes under /tmp (Claude Code 2.1.332), and the workspace lives under TMPDIR: a TMPDIR
# under /tmp moves out of it, any other TMPDIR (macOS's /var/folders/...) is kept.
printf '#!/bin/sh\necho "$TMPDIR" > "%s/tmpdir"\n' "$FAKE" > "$FAKE/tmp-claude"
chmod +x "$FAKE/tmp-claude"
mkdir -p "$FAKE/home"
for t in /tmp /tmp/x ""; do
    rm -f "$FAKE/tmpdir"
    PATH="$FAKE:$PATH" HOME="$FAKE/home" XDG_CACHE_HOME= TMPDIR="$t" TC_EVAL_CLAUDE="$FAKE/tmp-claude" TC_EVAL_LABEL=t \
        bash "$FAKE/root/scripts/eval.sh" 1 >/dev/null 2>&1
    got="$(cat "$FAKE/tmpdir" 2>/dev/null)"
    [ "$got" = "$FAKE/home/.cache/tc-eval-tmp" ] || { echo "    TMPDIR '$t' should move to \$HOME/.cache/tc-eval-tmp, got '$got'"; exit 1; }
    [ -d "$got" ] || { echo "    eval.sh should create the TMPDIR it sets: $got"; exit 1; }
done
rm -f "$FAKE/tmpdir"
PATH="$FAKE:$PATH" TMPDIR=/var/folders/xy/T TC_EVAL_CLAUDE="$FAKE/tmp-claude" TC_EVAL_LABEL=t bash "$FAKE/root/scripts/eval.sh" 1 >/dev/null 2>&1
[ "$(cat "$FAKE/tmpdir" 2>/dev/null)" = /var/folders/xy/T ] || { echo "    a TMPDIR outside /tmp should be kept"; exit 1; }
exit 0
