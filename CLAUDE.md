# Dotfiles

Personal macOS dotfiles managed with [dotbot](https://github.com/anishathalye/dotbot). Shell is fish, editor is neovim (lazy.nvim), terminal is kitty with tmux.

## Layout
- `./install` runs `mac.conf.yaml` then `default.conf.yaml`. Each stage runs even if an earlier one fails.
- `config/*` is linked into `~/.config`; `claude/*` is linked into `~/.claude` (global Claude Code settings and hooks, not this repo's `.claude/`).
- `scripts/` holds install helpers plus `verify.sh` and `test-hooks.sh`.

## Where things go
- CLI tools and fonts: `Brewfile`. GUI apps (casks): `Brewfile.apps`.
- Node and yarn come from Volta, not Homebrew. Don't add `node`/`yarn` to a Brewfile.
- Anything a new tool needs after install (init lines, one-time setup): fish init in `config/fish/config.fish` (interactive-only), one-time commands in `scripts/mac-post-install.sh`.
- Git shortcuts are fish abbreviations in `config/fish/conf.d/aliases.fish`.
- Machine-specific or secret values never go in the repo: use gitignored `config/fish/local.fish` and `config/fish/conf.d/secrets.fish` (see the `.example` files).
- `config/fish/conf.d/virtualfish-loader.fish` and `config/fish/fish_variables` are generated; don't edit or commit them.

## Verifying changes
- `make lint` (shellcheck + fish syntax), `make test-hooks` (Claude notification hook), `make verify` (this machine's setup), `make brew-check`, `make test-vm` (full install in a throwaway Tart VM; slow, ask before the first ~25 GB image pull).
- After editing the install flow or a Brewfile, run `make brew-check` and report any caveats before committing.
- Removing a dependency: grep the whole repo (Brewfiles, scripts, fish config, tmux, nvim) and remove every reference together.

## Commits
- One logical change per commit, with a short descriptive message.
- Don't commit `config/nvim/lazy-lock.json` or `claude/settings.json` together with unrelated changes. Commit them separately when asked.
- Don't push unless asked.

## Claude Code notifications
`claude/hooks/notify.sh` is deliberately quiet: tmux bell for in-terminal flagging, a macOS notification only when kitty isn't frontmost, and only for permission prompts or turns of 60s or more. Keep it that way; run `make test-hooks` after changing it.

## Project hooks (`.claude/settings.json`)
- `.claude/hooks/check-edit.sh` lints `.sh` and `.fish` files right after edits (and runs `make test-hooks` when the notification hook changes). Fix what it reports in the same turn.
- `.claude/hooks/block-generated.sh` blocks edits to generated files (`fish_variables`, `virtualfish-loader.fish`, `Brewfile.lock.json`, `lazy-lock.json`). If you're blocked, edit the source of truth instead.
