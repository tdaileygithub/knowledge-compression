SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

PATH := $(CURDIR)/node_modules/.bin:$(PATH)
export PATH

CACHE_DIR := $(CURDIR)/.cache
export XDG_CACHE_HOME := $(CACHE_DIR)
export HUGO_CACHEDIR := $(CACHE_DIR)/hugo
export GOPATH := $(CACHE_DIR)/go
export GOMODCACHE := $(CACHE_DIR)/go/pkg/mod
export GOCACHE := $(CACHE_DIR)/go-build
export npm_config_cache := $(CACHE_DIR)/npm

BASE_URL ?=
PORT ?= 1313
HUGO_POLL ?= 700ms
GIT_COMMIT ?= $(shell git rev-parse --short HEAD 2>/dev/null)
TRIVY_SEVERITY ?= HIGH,CRITICAL
RUST_TOOL_BINS ?= rumdl lychee taplo cargo-audit pagefind
HUGO_FLAGS := --gc --minify --cleanDestinationDir
ifneq ($(BASE_URL),)
	HUGO_FLAGS += --baseURL $(BASE_URL)
endif

.PHONY: help deps upgrade-go build preview serve lint fmt compress-pdfs vuln-go vuln-rust vuln-deps vuln check-links check clean

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ { printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

deps: ## Install npm dependencies and fetch Hugo modules
	@if [ -f package-lock.json ]; then npm ci; else npm install; fi
	hugo mod get

upgrade-go: ## Upgrade Go/Hugo modules in go.mod and tidy
	hugo mod get -u
	hugo mod tidy

build: ## Build production static site and Pagefind search index into public/
	HUGO_ENVIRONMENT=production HUGO_GIT_COMMIT=$(GIT_COMMIT) hugo $(HUGO_FLAGS)
	pagefind --site public --root-selector "main" --exclude-selectors "nav.td-breadcrumbs,.td-page-meta,.td-footer"

preview: build ## Build production site with search index and serve public/ locally
	pagefind --site public --serve --port $(PORT)

serve: ## Run local Hugo dev server with live reload on 0.0.0.0:1313
	HUGO_GIT_COMMIT=$(GIT_COMMIT) hugo server -D --bind 0.0.0.0 --port $(PORT) --liveReloadPort $(PORT) --poll $(HUGO_POLL) --navigateToChanged --disableFastRender

lint: ## Lint Markdown (rumdl) and TOML (taplo)
	rumdl check .
	taplo fmt --check

fmt: ## Format Markdown (rumdl) and TOML (taplo)
	rumdl fmt .
	taplo fmt

compress-pdfs: ## Compress PDFs in static/pdfs/ for web viewing (Ghostscript)
	bash scripts/compress-pdfs.sh

vuln-go: ## Scan Go modules and toolchain for known vulnerabilities (govulncheck)
	govulncheck -scan=module

vuln-rust: ## Audit Cargo.lock files and installed Rust CLI binaries (cargo-audit)
	@set -euo pipefail; \
	found_lock=0; \
	while IFS= read -r lockfile; do \
		found_lock=1; \
		echo "Auditing $$lockfile..."; \
		cargo-audit audit --file "$$lockfile"; \
	done < <(find . -name Cargo.lock -not -path '*/node_modules/*' -not -path '*/public/*' -not -path '*/target/*' -not -path '*/.cache/*'); \
	if [ "$$found_lock" -eq 0 ]; then \
		echo "No Cargo.lock files found in repository; auditing installed Rust CLI binaries..."; \
	fi; \
	for tool in $(RUST_TOOL_BINS); do \
		if bin_path="$$(command -v "$$tool" 2>/dev/null)"; then \
			echo "Auditing binary $$bin_path (advisory)..."; \
			set +e; \
			output="$$(cargo-audit audit bin "$$bin_path" 2>&1)"; \
			rc=$$?; \
			set -e; \
			echo "$$output"; \
			if [ $$rc -ne 0 ]; then \
				if echo "$$output" | grep -qi "No dependency information found"; then \
					echo "Note: $$tool is stripped or lacks embedded dependency metadata; skipping."; \
				else \
					echo "Warning: upstream advisories found in precompiled dev tool $$tool (advisory-only; non-blocking)."; \
				fi; \
			fi; \
		fi; \
	done

vuln-deps: ## Scan dependencies (go.mod, package-lock.json) and Dockerfile (trivy)
	trivy fs --scanners vuln,misconfig --severity $(TRIVY_SEVERITY) --exit-code 1 --skip-dirs public,node_modules,.cache .

vuln: vuln-go vuln-rust vuln-deps ## Run all vulnerability scans

check-links: ## Check internal links in generated site (lychee)
	lychee --config lychee.toml public

check: lint vuln build check-links ## Run all checks and build

clean: ## Remove generated build artifacts
	rm -rf public resources/_gen .hugo_build.lock
