.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make [target]\n"} \
	/^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: xcode
xcode: ## Fail unless the selected Xcode is the one .xcode-version pins
	@scripts/check-xcode.sh

.PHONY: build
build: ## Clean build with warnings as errors; the log stays in build/xcodebuild.log
	@scripts/build.sh

.PHONY: check
check: xcode build ## Run every quality gate, stopping at the first that fails
