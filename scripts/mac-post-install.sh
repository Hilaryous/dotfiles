#!/bin/bash
# Post-`brew bundle` setup for things Homebrew only mentions in its caveats.
# Safe to re-run.

if [ "$(uname -m)" = "arm64" ]; then
  BREW_PREFIX="/opt/homebrew"
else
  BREW_PREFIX="/usr/local"
fi
export PATH="$HOME/.volta/bin:$BREW_PREFIX/bin:$PATH"

# git-lfs: install the global git filters (hooks go in core.hooksPath)
mkdir -p "$HOME/.git-hooks"
git lfs install

# Node + yarn via Volta (instead of Homebrew's yarn/node)
if command -v volta >/dev/null; then
  volta install node yarn
fi

# Claude Code hooks notify via terminal-notifier. macOS only lets the user grant
# notification permission, so send one test notification (once) to trigger the
# system prompt. If it was previously denied, enable it in
# System Settings > Notifications > terminal-notifier (tccutil can't reset it).
NOTIFY_MARKER="$HOME/.local/state/dotfiles/terminal-notifier-prompted"
if command -v terminal-notifier >/dev/null && [ ! -f "$NOTIFY_MARKER" ]; then
  terminal-notifier -title "Dotfiles" -message "Allow notifications so Claude Code can alert you." -sound Glass
  mkdir -p "$(dirname "$NOTIFY_MARKER")" && touch "$NOTIFY_MARKER"
fi

# kitty's fish completions are static; generate them once instead of running
# `kitty +complete setup fish` (~50 ms) on every shell start. Output is gitignored.
REPO="$(cd "$(dirname "$0")/.." && pwd)"
if command -v kitty >/dev/null; then
  mkdir -p "$REPO/config/fish/completions"
  kitty +complete setup fish > "$REPO/config/fish/completions/kitty.fish"
  # fish autoloads completions by command name; the script covers all three
  for cmd in kitten clone-in-kitty; do
    cp "$REPO/config/fish/completions/kitty.fish" "$REPO/config/fish/completions/$cmd.fish"
  done
fi
