#!/bin/bash
# Move any real (non-symlink) files that ./install is about to link over into
# ~/dotfiles-backup-<date>/, so dotbot (which no longer forces) can link cleanly.
# Symlinks and missing paths are left alone. Safe to re-run.
# Skip with DOTFILES_NO_BACKUP=1. Keep the target list in sync with default.conf.yaml.

[ -n "${DOTFILES_NO_BACKUP:-}" ] && { echo "DOTFILES_NO_BACKUP set: skipping backup of existing files."; exit 0; }

REPO="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP="$HOME/dotfiles-backup-$(date +%Y%m%d)"
moved=0

backup() { # backup <path under $HOME>
  local target="$1" rel
  [ -e "$target" ] && [ ! -L "$target" ] || return 0
  rel="${target#"$HOME"/}"
  mkdir -p "$BACKUP/$(dirname "$rel")"
  mv "$target" "$BACKUP/$rel" && echo "  backed up ~/$rel -> $BACKUP/$rel" && moved=$((moved + 1))
}

backup "$HOME/.gitconfig"
backup "$HOME/.tmux.conf"
for src in "$REPO"/config/*; do backup "$HOME/.config/$(basename "$src")"; done
for src in "$REPO"/aws/*;    do backup "$HOME/.aws/$(basename "$src")"; done
for src in "$REPO"/claude/*; do
  # settings.json is seeded, not linked (see default.conf.yaml), so leave the real one alone
  [ "$(basename "$src")" = settings.json ] && continue
  backup "$HOME/.claude/$(basename "$src")"
done

if [ "$moved" -gt 0 ]; then
  echo "Backed up $moved existing item(s) to $BACKUP"
else
  echo "No existing files to back up."
fi
