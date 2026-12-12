---
name: install-check
description: Run the dotfiles install, triage any failures or caveats, fix them, and commit
---
1. Run `./install` and capture all output. Then run `make verify`, `make lint` and `make test-hooks`.
2. Build one table of every failure, warning and Homebrew caveat: issue, cause, proposed fix. Show it before changing anything.
3. Apply approved fixes, following the placement rules in CLAUDE.md, then re-run the failing check to confirm it is clean.
4. Commit each logical fix separately with a descriptive message. Don't push.
5. List anything that needs the user (macOS permission prompts, `prefix + I` in tmux, secrets) rather than trying to automate it.
