# Dotfiles

My personal dotfiles

## Getting started

To get up and running on a new machine run:

```
git clone git@github.com:Hilaryous/dotfiles.git --recursive
cd dotfiles && ./install
```

## What `./install` does

It runs two dotbot configs in order. A failure in one stage does not stop the next; failures are summarized at the end.

0. Before either stage, `scripts/backup-existing.sh` moves any real files that would be linked over (`~/.gitconfig`, `~/.config/nvim`, `~/.claude/settings.json`, ...) into `~/dotfiles-backup-<date>/`. Skip with `DOTFILES_NO_BACKUP=1`.
1. `mac.conf.yaml`
   - `scripts/mac-pre-install.sh`: installs/updates Homebrew, registers fish in `/etc/shells`, sets it as the login shell
   - `brew bundle` for `Brewfile` (CLI tools, fonts), then `Brewfile.apps` (GUI apps)
   - `scripts/mac-post-install.sh`: `git lfs install`, Node and yarn via Volta
2. `default.conf.yaml`
   - symlinks configs into `~` and `~/.config`
   - `scripts/python-setup.sh`: pyenv Python (`PYTHON_VERSION` env var overrides the version)
   - installs TPM (tmux plugin manager)

To run a single stage: `dotbot/bin/dotbot -d . -c mac.conf.yaml` (or `default.conf.yaml`).

## Manual steps after the first install

- System Settings → Privacy & Security → App Management: allow your terminal (needed for `brew install --adopt` of apps you installed by hand)
- Click **Allow** on the terminal-notifier notification prompt that `./install` triggers (used by Claude Code hooks). If you denied it earlier, enable it in System Settings → Notifications → terminal-notifier, delete `~/.local/state/dotfiles/terminal-notifier-prompted`, and re-run `scripts/mac-post-install.sh`
- In tmux, press `prefix + I` to install plugins
- Create local, untracked config as needed:
  - `config/fish/conf.d/secrets.fish` from `secrets.fish.example`
  - `config/fish/local.fish` from `local.fish.example` (machine-specific overrides)

## Maintenance

```
make lint          # shellcheck scripts + fish syntax check (also runs in CI)
make brew-check    # is everything in the Brewfiles installed?
make brew-cleanup  # list installed packages missing from the Brewfile (dry run)
```

## Pulling changes
New changes can be updated locally by running:

```
git pull
./install
```

## Components

- [dotbot](https://github.com/anishathalye/dotbot)
- [kitty](https://sw.kovidgoyal.net/kitty)
- [fish config](https://fishshell.com/)
    - [starship](https://starship.rs/)
    - [fzf](https://github.com/junegunn/fzf)
- [neovim](https://github.com/neovim/neovim) and [lazy.nvim](https://github.com/folke/lazy.nvim)


