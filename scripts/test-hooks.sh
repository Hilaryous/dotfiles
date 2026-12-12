#!/bin/bash
# Exercise claude/hooks/notify.sh with sample payloads in dry-run mode.
# Nothing is sent: notify.sh prints "NOTIFY ..." instead of calling terminal-notifier.
# `make test-hooks` runs this.

HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/claude/hooks/notify.sh"
export CLAUDE_NOTIFY_DRY_RUN=1
TMPDIR="$(mktemp -d)"
export TMPDIR
unset TMUX_PANE
trap 'rm -rf "$TMPDIR"' EXIT

failures=0
# run EVENT_JSON  -> echoes the hook's output, with front app / min seconds from env
run() { echo "$1" | bash "$HOOK"; }

expect() { # expect "description" "NOTIFY"|"" "$actual"
  local desc="$1" want="$2" got="$3"
  if { [ -n "$want" ] && [[ "$got" == *"$want"* ]]; } || { [ -z "$want" ] && [ -z "$got" ]; }; then
    echo "  ok    $desc"
  else
    echo "  FAIL  $desc (wanted '${want:-nothing}', got '${got:-nothing}')"
    failures=$((failures + 1))
  fi
}

PERM='{"hook_event_name":"Notification","notification_type":"permission_prompt","message":"Allow Bash?","cwd":"/tmp/demo","session_id":"s1"}'
IDLE='{"hook_event_name":"Notification","notification_type":"idle_prompt","message":"waiting","cwd":"/tmp/demo","session_id":"s1"}'
PROMPT='{"hook_event_name":"UserPromptSubmit","cwd":"/tmp/demo","session_id":"s2"}'
STOP='{"hook_event_name":"Stop","cwd":"/tmp/demo","session_id":"s2"}'
STOP_ACTIVE='{"hook_event_name":"Stop","stop_hook_active":true,"cwd":"/tmp/demo","session_id":"s2"}'

export CLAUDE_NOTIFY_FRONT_APP="Safari"
expect "permission prompt while away from kitty notifies" "NOTIFY" "$(run "$PERM")"
expect "notification title names the project" "Claude · demo" "$(run "$PERM")"
expect "idle prompt is ignored" "" "$(run "$IDLE")"
expect "unknown event is ignored" "" "$(run '{"hook_event_name":"PreToolUse","session_id":"s3"}')"

export CLAUDE_NOTIFY_FRONT_APP="kitty"
expect "permission prompt while in kitty stays silent" "" "$(run "$PERM")"

export CLAUDE_NOTIFY_FRONT_APP="Safari"
run "$PROMPT" >/dev/null
expect "short turn does not notify on Stop" "" "$(run "$STOP")"

run "$PROMPT" >/dev/null
expect "long turn notifies on Stop" "NOTIFY" "$(CLAUDE_NOTIFY_MIN_SECONDS=0 run "$STOP")"

run "$PROMPT" >/dev/null
expect "stop_hook_active is ignored" "" "$(CLAUDE_NOTIFY_MIN_SECONDS=0 run "$STOP_ACTIVE")"

expect "Stop without a recorded start is ignored" "" "$(CLAUDE_NOTIFY_MIN_SECONDS=0 run '{"hook_event_name":"Stop","cwd":"/tmp/demo","session_id":"never-started"}')"

echo
if [ "$failures" -gt 0 ]; then echo "$failures test(s) failed."; exit 1; fi
echo "All hook tests passed."
