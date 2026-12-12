#!/bin/bash
# PostToolUse hook (Write|Edit): lint a file right after Claude edits it.
# Silent on success. On failure, prints the problem to stderr and exits 2 so
# Claude sees it and can fix it in the same turn.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

FILE=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$FILE" ] && [ -f "$FILE" ] || exit 0

ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
REL="${FILE#"$ROOT"/}"

fail() { echo "$1" >&2; exit 2; }

case "$REL" in
  install|*.sh)
    if command -v shellcheck >/dev/null; then
      out=$(shellcheck "$FILE" 2>&1) || fail "shellcheck found problems in $REL:
$out"
    fi
    ;;
  *.fish)
    if command -v fish >/dev/null; then
      out=$(fish --no-execute "$FILE" 2>&1) || fail "fish syntax error in $REL:
$out"
    fi
    ;;
esac

# The notification hook has tests; run them when it (or the tests) change.
case "$REL" in
  claude/hooks/notify.sh|scripts/test-hooks.sh)
    out=$(cd "$ROOT" && bash scripts/test-hooks.sh 2>&1) || fail "scripts/test-hooks.sh failed after editing $REL:
$out"
    ;;
esac

exit 0
