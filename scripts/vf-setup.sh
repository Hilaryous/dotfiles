#!/bin/bash
# Set up pyenv's Python and virtualfish. Safe to re-run.

PYTHON_VERSION="${PYTHON_VERSION:-3.12.2}"

if [ "$(uname -m)" = "arm64" ]; then
  BREW_PREFIX="/opt/homebrew"
else
  BREW_PREFIX="/usr/local"
fi
export PATH="$BREW_PREFIX/bin:$PATH"
export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"

if ! command -v pyenv >/dev/null; then
  echo 'Installing pyenv'
  brew install pyenv || exit 1
fi

echo "Installing python $PYTHON_VERSION (skipped if present)"
pyenv install -s "$PYTHON_VERSION" || exit 1

echo "Setting python $PYTHON_VERSION as global"
pyenv global "$PYTHON_VERSION"

PY="$PYENV_ROOT/versions/$PYTHON_VERSION/bin/python"

echo 'Installing virtualfish and setuptools'
"$PY" -m pip install --quiet --disable-pip-version-check virtualfish setuptools || exit 1

# `vf install` generates ~/.config/fish/conf.d/virtualfish-loader.fish
# (gitignored, since it embeds machine-specific paths)
echo 'Setting up virtual fish'
PATH="$PYENV_ROOT/versions/$PYTHON_VERSION/bin:$PATH" vf install
