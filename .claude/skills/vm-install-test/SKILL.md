---
name: vm-install-test
description: Test the dotfiles install on a fresh macOS VM with Tart, then fix what breaks and re-test
---
Use this to find problems that only show up on a brand-new machine.

1. Check `tart list`. If there is no `dotfiles-base` VM, tell the user the first run downloads about 25 GB and ask before continuing. If `tart` is missing, point them to the instructions printed by `scripts/test-in-vm.sh`.
2. Run `make test-vm ARGS="--no-apps"` (add `--twice` to check idempotency). It takes a while: run it in the background and wait for it to finish rather than polling. Use the log path it prints.
3. Read the log. Make one table of every failure, warning and Homebrew caveat: step, cause, proposed fix. Show it before editing anything.
4. Apply approved fixes using the placement rules in CLAUDE.md. Run `make lint` and `make test-hooks` locally.
5. Re-run `make test-vm`. Stop after 3 iterations and summarize what is left.
6. Commit each logical fix separately. Do not push.

Notes:
- Differences from a real machine are expected: the VM has no GUI session, so notification permission and App Management can't be tested, and the base image already includes Homebrew and the Xcode command line tools. Report those as "not testable here", not as bugs.
- The VM is deleted after each run. Use `--keep` only when debugging, and delete it afterwards with `tart stop` and `tart delete`.
