.PHONY: lint brew-check brew-cleanup

lint:
	shellcheck install scripts/*.sh
	for f in config/fish/config.fish config/fish/conf.d/aliases.fish; do fish --no-execute $$f; done

# Verify everything in the Brewfiles is installed
brew-check:
	brew bundle check --file=Brewfile
	brew bundle check --file=Brewfile.apps

# Show (don't remove) packages installed but not listed in the Brewfiles
brew-cleanup:
	brew bundle cleanup --file=Brewfile
