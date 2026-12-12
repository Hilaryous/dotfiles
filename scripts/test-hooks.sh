#!/bin/bash
# Exercise claude/hooks/notify.sh with sample payloads in dry-run mode.
# Nothing is sent: notify.sh prints "NOTIFY ..." instead of calling terminal-notifier.
# `make test-hooks` runs this.

# shellcheck disable=SC2016  # fixture scripts are written with literal $ on purpose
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

# --- Project hooks (.claude/hooks) ---
REPO_ROOT="$(cd "$(dirname "$HOOK")/../.." && pwd)"
PROJ="$REPO_ROOT/.claude/hooks"
export CLAUDE_PROJECT_DIR="$REPO_ROOT"

expect_exit() { # expect_exit "description" WANT_CODE script payload
  local desc="$1" want="$2" script="$3" payload="$4" got
  echo "$payload" | bash "$script" >/dev/null 2>&1
  got=$?
  if [ "$got" -eq "$want" ]; then echo "  ok    $desc"; else
    echo "  FAIL  $desc (wanted exit $want, got $got)"; failures=$((failures + 1)); fi
}
payload() { printf '{"tool_input":{"file_path":"%s"}}' "$1"; }

printf '#!/bin/bash\necho "$1"\n' > "$TMPDIR/good.sh"
printf '#!/bin/bash\nx=$(date); echo $x $y\nfoo=(\n' > "$TMPDIR/bad.sh"
printf 'set -gx A 1\n' > "$TMPDIR/good.fish"
printf 'if true\n' > "$TMPDIR/bad.fish"

if command -v shellcheck >/dev/null; then
  expect_exit "check-edit passes a clean .sh file" 0 "$PROJ/check-edit.sh" "$(payload "$TMPDIR/good.sh")"
  expect_exit "check-edit rejects a broken .sh file" 2 "$PROJ/check-edit.sh" "$(payload "$TMPDIR/bad.sh")"
fi
if command -v fish >/dev/null; then
  expect_exit "check-edit passes a clean .fish file" 0 "$PROJ/check-edit.sh" "$(payload "$TMPDIR/good.fish")"
  expect_exit "check-edit rejects a broken .fish file" 2 "$PROJ/check-edit.sh" "$(payload "$TMPDIR/bad.fish")"
fi
expect_exit "check-edit ignores other file types" 0 "$PROJ/check-edit.sh" "$(payload "$TMPDIR/notes.txt")"

for f in config/fish/fish_variables config/fish/conf.d/virtualfish-loader.fish Brewfile.lock.json config/nvim/lazy-lock.json; do
  expect_exit "block-generated blocks $f" 2 "$PROJ/block-generated.sh" "$(payload "/repo/$f")"
done
expect_exit "block-generated allows normal files" 0 "$PROJ/block-generated.sh" "$(payload "/repo/config/fish/config.fish")"

echo
if [ "$failures" -gt 0 ]; then echo "$failures test(s) failed."; exit 1; fi
echo "All hook tests passed."
