#!/bin/bash
# Test scripts/backup-existing.sh against a fake $HOME. `make test-backup` runs this.

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/backup-existing.sh"
FAKE="$(mktemp -d)"
trap 'rm -rf "$FAKE"' EXIT
failures=0

check() { # check "description" command...
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "  ok    $desc"; else echo "  FAIL  $desc"; failures=$((failures + 1)); fi
}

mkdir -p "$FAKE/.config/nvim" "$FAKE/.claude" "$FAKE/.aws" "$FAKE/target"
echo real > "$FAKE/.gitconfig"
echo real > "$FAKE/.aws/config"
echo real > "$FAKE/.config/nvim/init.lua"
echo real > "$FAKE/.claude/settings.json"
echo real > "$FAKE/.claude/statusline-command.sh"
ln -s "$FAKE/target" "$FAKE/.config/fish"     # already a symlink: must be left alone

HOME="$FAKE" bash "$SCRIPT" >/dev/null

BACKUP=""
for d in "$FAKE"/dotfiles-backup-*; do [ -d "$d" ] && BACKUP="$d"; done

# moved <path relative to $HOME>: gone from $HOME, present in the backup
moved() { [ ! -e "$FAKE/$1" ] && [ -e "$BACKUP/$1" ]; }
absent_from_backup() { [ ! -e "$BACKUP/$1" ]; }
second_run_is_noop() { HOME="$FAKE" bash "$SCRIPT" | grep -q "No existing files"; }
skip_flag_works() { HOME="$FAKE" DOTFILES_NO_BACKUP=1 bash "$SCRIPT" | grep -q "skipping"; }

check "real ~/.gitconfig moved to backup" moved .gitconfig
check "real ~/.aws/config moved to backup" moved .aws/config
check "real ~/.config/nvim directory moved with contents" moved .config/nvim/init.lua
check "real ~/.claude/statusline-command.sh moved to backup" moved .claude/statusline-command.sh
check "real ~/.claude/settings.json left in place" test -f "$FAKE/.claude/settings.json"
check "~/.claude/settings.json not backed up" absent_from_backup .claude/settings.json
check "existing symlink left alone" test -L "$FAKE/.config/fish"
check "missing paths are not created" absent_from_backup .tmux.conf
check "second run is a no-op" second_run_is_noop
check "DOTFILES_NO_BACKUP skips" skip_flag_works

echo
if [ "$failures" -gt 0 ]; then echo "$failures test(s) failed."; exit 1; fi
echo "All backup tests passed."
