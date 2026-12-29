.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make [target]\n"} \
	/^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: xcode
xcode: ## Fail unless the selected Xcode is the one .xcode-version pins
	@scripts/check-xcode.sh

.PHONY: format
format: ## Format every Swift file with SwiftFormat
	@scripts/format.sh

.PHONY: format-check
format-check: ## Fail on any Swift file SwiftFormat would change
	@scripts/format-check.sh

.PHONY: lint
lint: ## Fail on any SwiftLint finding, with every rule on
	@scripts/lint.sh

.PHONY: syntax-tests
syntax-tests: ## Run the syntax checker's own tests
	@scripts/syntax-tests.sh

.PHONY: syntax-check
syntax-check: ## Fail on doc or block comments and on control flow nested deeper than 5
	@scripts/syntax-check.sh

.PHONY: build
build: ## Clean build with warnings as errors; the log stays in build/xcodebuild.log
	@scripts/build.sh

.PHONY: analyze
analyze: ## Fail on any SwiftLint analyzer finding, reading the build's log (run make build first)
	@scripts/analyze.sh

.PHONY: check
check: xcode format-check lint syntax-tests syntax-check build analyze ## Run every quality gate, stopping at the first that fails
