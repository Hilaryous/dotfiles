#!/bin/bash
# Verify a machine is set up the way these dotfiles expect. Safe to re-run.
# Exits non-zero if any check fails. `make verify` runs this.

if [ "$(uname -m)" = "arm64" ]; then BREW_PREFIX="/opt/homebrew"; else BREW_PREFIX="/usr/local"; fi
export PATH="$HOME/.volta/bin:$BREW_PREFIX/bin:$PATH"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

failures=0
check() { # check "description" command...
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then
    echo "  ok    $desc"
  else
    echo "  FAIL  $desc"
    failures=$((failures + 1))
  fi
}
is_link_into_repo() { [ -L "$1" ] && [[ "$(readlink "$1")" == "$REPO"* ]]; }
# Every $HOME/... script that ~/.claude/settings.json runs must exist (it's per-machine, not linked,
# so it can go stale when hook scripts in the repo are renamed or removed).
claude_hooks_exist() {
  local p
  while read -r p; do [ -e "${p/\$HOME/$HOME}" ] || return 1
  done < <(jq -r '.. | .command? // empty' "$HOME/.claude/settings.json" | grep -o '\$HOME/[^ ]*')
}
login_shell_is_fish() { [[ "$(dscl . -read "$HOME" UserShell 2>/dev/null | awk '{print $2}')" == */fish ]]; }
volta_wins() { [[ "$(command -v yarn)" == "$HOME/.volta/"* && "$(command -v node)" == "$HOME/.volta/"* ]]; }

echo "Shell"
check "login shell is fish" login_shell_is_fish
check "fish listed in /etc/shells" grep -qx "$BREW_PREFIX/bin/fish" /etc/shells
check "volta's node and yarn come first on PATH" volta_wins

echo "Packages"
check "Brewfile satisfied" brew bundle check --file="$REPO/Brewfile"
check "Brewfile.apps satisfied" brew bundle check --file="$REPO/Brewfile.apps"
check "git-lfs filters installed" git config --global --get filter.lfs.clean

echo "Links"
check ".gitconfig linked into repo" is_link_into_repo "$HOME/.gitconfig"
check ".tmux.conf linked into repo" is_link_into_repo "$HOME/.tmux.conf"
check ".config/nvim linked into repo" is_link_into_repo "$HOME/.config/nvim"
check ".config/fish linked into repo" is_link_into_repo "$HOME/.config/fish"
check ".claude/settings.json exists" test -f "$HOME/.claude/settings.json"
check ".claude/settings.json hooks all exist" claude_hooks_exist
check ".claude/hooks linked into repo" is_link_into_repo "$HOME/.claude/hooks"

echo "tmux"
check "TPM installed" test -d "$HOME/.tmux/plugins/tpm"
check "tmux plugins installed (prefix + I)" test -d "$HOME/.tmux/plugins/tmux-battery"

echo "Claude Code notifications"
check "terminal-notifier installed" command -v terminal-notifier
check "notification permission prompt was triggered" test -f "$HOME/.local/state/dotfiles/terminal-notifier-prompted"

echo
echo "Not checkable from a script: allow terminal-notifier in System Settings > Notifications,"
echo "and App Management access for your terminal (see README)."

if [ "$failures" -gt 0 ]; then
  echo; echo "$failures check(s) failed."
  exit 1
fi
echo; echo "All checks passed."
