.PHONY: validate install-tools

ACTIONLINT_VERSION := 1.7.4
ACTIONLINT_URL     := https://github.com/rhysd/actionlint/releases/download/v$(ACTIONLINT_VERSION)/actionlint_$(ACTIONLINT_VERSION)_linux_amd64.tar.gz

BIN := $(HOME)/.local/bin

validate: ## Lint all workflow YAML with actionlint and yamllint
	@echo "==> actionlint"
	actionlint .github/workflows/*.yml
	@echo "==> yamllint"
	yamllint -c .yamllint.yml .github/

install-tools: ## Download actionlint and check yamllint is available
	@mkdir -p $(BIN)
	@if ! command -v actionlint >/dev/null 2>&1; then \
	    echo "Installing actionlint $(ACTIONLINT_VERSION)..."; \
	    curl -sSfL $(ACTIONLINT_URL) | tar -xz -C /tmp actionlint; \
	    mv /tmp/actionlint $(BIN)/actionlint; \
	    chmod +x $(BIN)/actionlint; \
	    echo "actionlint installed to $(BIN)/actionlint"; \
	else \
	    echo "actionlint already on PATH: $$(command -v actionlint)"; \
	fi
	@if ! command -v yamllint >/dev/null 2>&1; then \
	    pip3 install --quiet yamllint; \
	fi
	@echo "Tools ready."
