#!/bin/bash
# PreToolUse hook (Write|Edit): refuse to edit files that other tools generate.
# Exits 2 with an explanation so Claude knows why and what to do instead.

FILE=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$FILE" ] || exit 0

case "$(basename "$FILE")" in
  fish_variables)
    WHY="fish rewrites it itself (universal variables). Set variables in config/fish/config.fish instead." ;;
  virtualfish-loader.fish)
    WHY="'vf install' generates it (scripts/vf-setup.sh) and it embeds machine-specific paths." ;;
  Brewfile.lock.json)
    WHY="'brew bundle' generates it. Edit Brewfile or Brewfile.apps instead." ;;
  lazy-lock.json)
    WHY="lazy.nvim manages it. Change plugins in config/nvim/lua and let ':Lazy' update the lockfile." ;;
  *) exit 0 ;;
esac

echo "Blocked: $(basename "$FILE") is generated, not hand-edited: $WHY If this edit is really intended, ask the user to make it or to disable this hook." >&2
exit 2
