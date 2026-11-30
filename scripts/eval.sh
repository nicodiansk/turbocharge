#!/usr/bin/env bash
# ABOUTME: Runs the evals/ suite with `claude plugin eval` under a cost cap, WITH and WITHOUT the plugin.
# ABOUTME: Writes raw results to evals/results/<label>/ (ignored) and a summary to evals/summary/<label>.md.
# Usage: eval.sh <max-cost-usd> [extra claude plugin eval args]
set -uo pipefail

CAP="${1:-}"
if [ -z "$CAP" ]; then
    echo "usage: scripts/eval.sh <max-cost-usd> [extra claude plugin eval args]" >&2
    echo "note: --trust-plugin with --allow-tools Bash Write Edit lets the model run shell commands and edit files inside the eval sandbox; run it only on a plugin you trust." >&2
    exit 1
fi
if ! printf '%s' "$CAP" | grep -Eq '^[0-9]+([.][0-9]+)?$' || ! awk -v c="$CAP" 'BEGIN { exit !(c > 0) }'; then
    echo "eval.sh: <max-cost-usd> must be a positive number, got '$CAP'" >&2
    exit 1
fi
shift

case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
        echo "run under WSL2, Linux or macOS: Claude Code has no sandbox on native Windows, so Bash-granted eval runs are refused" >&2
        exit 1 ;;
esac
CLAUDE_BIN="${TC_EVAL_CLAUDE:-$(command -v claude 2>/dev/null)}"
[ -n "$CLAUDE_BIN" ] || { echo "eval.sh: claude is not installed" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "eval.sh: jq is not installed" >&2; exit 1; }
case "$CLAUDE_BIN" in
    /mnt/*)
        echo "claude resolves to a Windows binary through WSL interop ($CLAUDE_BIN); install Claude Code for Linux in WSL (curl -fsSL https://claude.ai/install.sh | bash) and put ~/.local/bin first on PATH" >&2
        exit 1 ;;
esac

# `claude plugin eval` puts each workspace under TMPDIR, and its sandbox denies writes under /tmp (Claude Code
# 2.1.332): on Linux, with TMPDIR unset or under /tmp, a shell write in a case hits a read-only workspace.
case "${TMPDIR:-/tmp}" in
    /tmp|/tmp/*)
        TMPDIR="${XDG_CACHE_HOME:-$HOME/.cache}/tc-eval-tmp"
        mkdir -p "$TMPDIR" || { echo "eval.sh: cannot create $TMPDIR" >&2; exit 1; }
        export TMPDIR ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LABEL="${TC_EVAL_LABEL:-$(jq -r '.version' "$ROOT/.claude-plugin/plugin.json")}"
RESULT_DIR="$ROOT/evals/results/$LABEL"
RESULT="$RESULT_DIR/aggregate-result.json"

# --output-dir writes the same document and keeps progress printing through a long run.
"$CLAUDE_BIN" plugin eval "$ROOT" --trust-plugin --scaffold --allow-tools Bash Write Edit Workflow \
    --model "${TC_EVAL_MODEL:-claude-sonnet-5-5}" --judge-model "${TC_EVAL_JUDGE:-claude-sonnet-5-5}" \
    --threshold 0 --no-publish --max-cost-usd "$CAP" --output-dir "$RESULT_DIR" "$@"
EVAL_RC=$?

# The report runs even after a non-zero eval exit (2 = cost ceiling) so its reason prints.
if ! SUMMARY="$(bash "$ROOT/scripts/eval-report.sh" "$RESULT")"; then
    echo "eval.sh: eval-report rejected the run; evals/summary/$LABEL.md left unchanged" >&2
    exit 1
fi
mkdir -p "$ROOT/evals/summary"
printf '%s\n' "$SUMMARY" > "$ROOT/evals/summary/$LABEL.md"
printf '%s\n' "$SUMMARY"
exit "$EVAL_RC"
