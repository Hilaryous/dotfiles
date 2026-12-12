.PHONY: lint test-hooks test-backup test-vm verify profile-startup brew-check brew-cleanup

lint:
	shellcheck install scripts/*.sh claude/hooks/*.sh .claude/hooks/*.sh
	for f in config/fish/config.fish config/fish/conf.d/aliases.fish; do fish --no-execute $$f; done

# Dry-run the Claude Code notification hook against sample payloads
test-hooks:
	bash scripts/test-hooks.sh

# Test the backup of existing files against a fake $$HOME
test-backup:
	bash scripts/test-backup.sh

# Run ./install in a throwaway macOS VM (needs Tart; first run downloads ~25 GB).
# Pass flags with ARGS, e.g. make test-vm ARGS="--twice --no-apps"
test-vm:
	bash scripts/test-in-vm.sh $(ARGS)

# Check this machine is set up as the dotfiles expect (macOS)
verify:
	bash scripts/verify.sh

# Show the slowest parts of interactive fish startup
profile-startup:
	fish --profile-startup "$${TMPDIR:-/tmp}/fish-startup.log" -ic exit
	sort -k1 -n -r "$${TMPDIR:-/tmp}/fish-startup.log" | head -15

# Verify everything in the Brewfiles is installed
brew-check:
	brew bundle check --file=Brewfile
	brew bundle check --file=Brewfile.apps

# Show (don't remove) packages installed but not listed in the Brewfiles
brew-cleanup:
	brew bundle cleanup --file=Brewfile
