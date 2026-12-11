#!/bin/bash
# Post-`brew bundle` setup for things Homebrew only mentions in its caveats.
# Safe to re-run.

if [ "$(uname -m)" = "arm64" ]; then
  BREW_PREFIX="/opt/homebrew"
else
  BREW_PREFIX="/usr/local"
fi
export PATH="$HOME/.volta/bin:$BREW_PREFIX/bin:$PATH"

# git-lfs: install the global git filters
git lfs install

# Node + yarn via Volta (instead of Homebrew's yarn/node)
if command -v volta >/dev/null; then
  volta install node yarn
fi
