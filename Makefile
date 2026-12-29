.DEFAULT_GOAL := help

.PHONY: help install update prep apps apps-check dump-apps fonts bash setup-bash link services macos

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: prep apps fonts bash setup-bash link services macos ## Run all installation scripts
	@echo "==> All done."

update: bash link ## Fast dotfiles and bashrc sync (no brew or sudo)
	@echo "==> Dotfiles updated."

prep: ## Check permissions and create XDG directories
	./scripts/prep-env.sh

apps: ## Install Homebrew and MacPorts packages
	./scripts/install-apps.sh

apps-check: ## Check Brewfile drift without modifying packages
	@echo "==> Checking missing Brewfile entries..."
	@brew bundle check --file=configs/Brewfile --no-upgrade --verbose || true
	@echo "==> Checking installed packages not in Brewfile..."
	@# Without --force, cleanup asks before uninstalling; no stdin means it can only list
	@brew bundle cleanup --file=configs/Brewfile </dev/null || true

dump-apps: ## Dump installed Homebrew formulae and casks to Brewfile
	@brew bundle dump --file=configs/Brewfile --force
	@echo "==> Dumped Homebrew configuration to configs/Brewfile"

fonts: ## Install custom fonts
	./scripts/install-fonts.sh

bash: ## Build bashrc from modular sources
	$(MAKE) -C configs/.config/bash

setup-bash: ## Set Homebrew bash as default shell
	./scripts/setup-bash.sh

link: ## Symlink dotfiles into ~/.config and ~
	./scripts/relink-config.sh
	./scripts/relink-home.sh

services: ## Start or restart background services
	./scripts/launch-services.sh

macos: ## Apply macOS system defaults and disable telemetry
	./scripts/setup-macos.sh
