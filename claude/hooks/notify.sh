#!/bin/bash
# Low-noise Claude Code notifications, safe to run from many tmux panes.
#
# Wired up in settings.json for three events:
#   UserPromptSubmit  records when a turn started
#   Stop              signals only if the turn took >= CLAUDE_NOTIFY_MIN_SECONDS
#   Notification      signals for permission prompts / questions (not idle reminders)
#
# Two levels of signal:
#   1. tmux bell: silently flags the window in the status bar (non-current windows only).
#   2. macOS notification: only when kitty is NOT the frontmost app (you swiped away).
#      Clicking it focuses kitty and jumps to the pane that needs you.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

MIN_SECONDS="${CLAUDE_NOTIFY_MIN_SECONDS:-60}"
STATE_DIR="${TMPDIR:-/tmp}/claude-notify"
mkdir -p "$STATE_DIR"

INPUT=$(cat)
EVENT=$(jq -r '.hook_event_name // ""' <<<"$INPUT")
SESSION=$(jq -r '.session_id // "unknown"' <<<"$INPUT")
CWD=$(jq -r '.cwd // ""' <<<"$INPUT")
STARTED="$STATE_DIR/$SESSION"

case "$EVENT" in
  UserPromptSubmit)
    date +%s > "$STARTED"
    exit 0
    ;;
  Stop)
    [ "$(jq -r '.stop_hook_active // false' <<<"$INPUT")" = "true" ] && exit 0
    [ -f "$STARTED" ] || exit 0
    elapsed=$(( $(date +%s) - $(cat "$STARTED") ))
    rm -f "$STARTED"
    [ "$elapsed" -lt "$MIN_SECONDS" ] && exit 0
    MESSAGE="Finished, ready for input"
    SOUND=""
    ;;
  Notification)
    [ "$(jq -r '.notification_type // ""' <<<"$INPUT")" = "idle_prompt" ] && exit 0
    MESSAGE=$(jq -r '.message // "Needs your attention"' <<<"$INPUT")
    SOUND="Glass"
    ;;
  *)
    exit 0
    ;;
esac

PROJECT=$(basename "$CWD")
TITLE="Claude · ${PROJECT:-session}"

# Where this session lives in tmux (empty if not running in tmux)
WINDOW_ID="" PANE_TTY="" WINDOW_NAME=""
if [ -n "${TMUX_PANE:-}" ] && command -v tmux >/dev/null; then
  IFS='|' read -r WINDOW_ID WINDOW_NAME PANE_TTY < <(
    tmux display-message -p -t "$TMUX_PANE" '#{window_id}|#{window_name}|#{pane_tty}' 2>/dev/null
  )
  # 1. Silent signal: ring the bell on this pane's tty so tmux flags the window
  [ -n "$PANE_TTY" ] && printf '\a' > "$PANE_TTY" 2>/dev/null
fi

# 2. Only interrupt with a macOS notification if kitty isn't in front
# (CLAUDE_NOTIFY_FRONT_APP overrides detection; CLAUDE_NOTIFY_DRY_RUN=1 prints
# instead of notifying. Both exist for scripts/test-hooks.sh.)
FRONT_APP="${CLAUDE_NOTIFY_FRONT_APP:-$(lsappinfo info -only name "$(lsappinfo front)" 2>/dev/null)}"
if grep -qi 'kitty' <<<"$FRONT_APP"; then
  exit 0
fi

ARGS=(-title "$TITLE" -message "$MESSAGE" -group "claude-$SESSION" -activate net.kovidgoyal.kitty)
[ -n "$WINDOW_NAME" ] && ARGS+=(-subtitle "tmux: $WINDOW_NAME")
[ -n "$SOUND" ] && ARGS+=(-sound "$SOUND")
if [ -n "$WINDOW_ID" ]; then
  ARGS+=(-execute "$(command -v tmux) select-window -t '$WINDOW_ID' \; select-pane -t '$TMUX_PANE'")
fi
if [ -n "${CLAUDE_NOTIFY_DRY_RUN:-}" ]; then
  echo "NOTIFY ${ARGS[*]}"
else
  terminal-notifier "${ARGS[@]}"
fi

exit 0
