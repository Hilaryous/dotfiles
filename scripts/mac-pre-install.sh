#!/bin/bash
set -x

# Detect Homebrew prefix based on chip architecture
if [ "$(uname -m)" = "arm64" ]; then
  BREW_PREFIX="/opt/homebrew"
else
  BREW_PREFIX="/usr/local"
fi

BREW_BIN="$BREW_PREFIX/bin/brew"
FISH_BIN="$BREW_PREFIX/bin/fish"

# Install Homebrew if missing, otherwise update it
if [ ! -x "$BREW_BIN" ] && ! command -v brew >/dev/null; then
  echo 'Installing homebrew'
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  echo 'Run post install'
  eval "$($BREW_BIN shellenv)"
  (echo; echo "eval \"\$($BREW_BIN shellenv)\"") >> ~/.zprofile
else
  echo 'Updating homebrew'
  eval "$($BREW_BIN shellenv)"
  brew update
fi

# Add fish to /etc/shells (once) and make it the default shell
if ! grep -qx "$FISH_BIN" /etc/shells; then
  echo "Adding $FISH_BIN to /etc/shells, this will require a password"
  echo "$FISH_BIN" | sudo tee -a /etc/shells
fi

if [ "$SHELL" != "$FISH_BIN" ]; then
  echo 'Changing default shell to fish, this will require a password'
  sudo chsh -s "$FISH_BIN" "$USER"
else
  echo "Shell already set to fish, skipping."
fi
