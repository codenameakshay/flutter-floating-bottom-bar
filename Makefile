# Makefile for flutter-floating-bottom-bar
#
# Layout:
#   ./         -> the published Flutter package (flutter_floating_bottom_bar)
#   example/   -> demo/example app
#
# Override the Flutter binary if needed, e.g.:
#   make get FLUTTER="flutter"
# Defaults to fvm (the repo pins a Flutter version in .fvmrc).

FLUTTER ?= fvm flutter
DART    ?= fvm dart

PKG_DIR := .
APP_DIR := example

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------

.PHONY: setup
setup: get-pkg get-app ## Fetch deps for both the package and the example app

.PHONY: get
get: setup ## Alias for setup

.PHONY: get-pkg
get-pkg: ## Fetch package dependencies
	cd $(PKG_DIR) && $(FLUTTER) pub get

.PHONY: get-app
get-app: ## Fetch example app dependencies
	cd $(APP_DIR) && $(FLUTTER) pub get

.PHONY: upgrade
upgrade: ## Upgrade dependencies in package and app
	cd $(PKG_DIR) && $(FLUTTER) pub upgrade
	cd $(APP_DIR) && $(FLUTTER) pub upgrade

# ---------------------------------------------------------------------------
# Quality
# ---------------------------------------------------------------------------

.PHONY: format
format: ## Format all Dart code
	$(DART) format .

.PHONY: format-check
format-check: ## Check formatting without writing changes
	$(DART) format --output=none --set-exit-if-changed .

.PHONY: analyze
analyze: analyze-pkg analyze-app ## Run static analysis on package and app

.PHONY: analyze-pkg
analyze-pkg:
	cd $(PKG_DIR) && $(FLUTTER) analyze

.PHONY: analyze-app
analyze-app:
	cd $(APP_DIR) && $(FLUTTER) analyze

.PHONY: test
test: test-pkg test-app ## Run tests for package and app

.PHONY: test-pkg
test-pkg:
	cd $(PKG_DIR) && $(FLUTTER) test --exclude-tags golden

.PHONY: test-app
test-app:
	cd $(APP_DIR) && $(FLUTTER) test

.PHONY: check
check: format-check analyze test gallery-check ## Format check + analyze + test (goldens run with make goldens)
	@echo "Goldens are not part of make check. They render only on the pinned Linux setup:"
	@echo "  make goldens         check them in Docker"
	@echo "  make goldens-update  regenerate them in Docker"

# ---------------------------------------------------------------------------
# Benchmark
# ---------------------------------------------------------------------------

BENCH_APP := $(APP_DIR)/build/macos/Build/Products/Profile/floating_bottom_bar.app
BENCH_OUT := $(APP_DIR)/build/bench

# Xcode 27 rejects the macOS 10.15 target the example asks for, and its lipo
# rejects the way Flutter 3.44 checks a universal build. `open` puts the window
# in front, because macOS draws no frames for a covered one.
.PHONY: bench
bench: ## Print the bar's frame times from a macOS profile build (2 minutes)
	cd $(APP_DIR) && FLUTTER_XCODE_MACOSX_DEPLOYMENT_TARGET=12.0 \
		FLUTTER_XCODE_ARCHS=$$(uname -m) \
		$(FLUTTER) build macos --profile -t benchmark/frame_times.dart
	@: > $(BENCH_OUT).txt; : > $(BENCH_OUT).err
	open -W -n --stdout $(BENCH_OUT).txt --stderr $(BENCH_OUT).err $(BENCH_APP)
	@grep -v '^flutter:' $(BENCH_OUT).txt || { cat $(BENCH_OUT).err; exit 1; }

# ---------------------------------------------------------------------------
# Goldens and the gallery (pinned Linux setup in Docker, see CONTRIBUTING.md)
# ---------------------------------------------------------------------------

.PHONY: goldens
goldens: ## Check the goldens on the pinned Linux setup in Docker
	./tool/goldens/run.sh check

.PHONY: goldens-update
goldens-update: ## Regenerate the goldens on the pinned Linux setup in Docker
	./tool/goldens/run.sh update
	$(DART) run tool/gallery.dart --check

.PHONY: gallery
gallery: ## Build the golden gallery page into build/gallery
	$(DART) run tool/gallery.dart --out build/gallery

.PHONY: gallery-check
gallery-check: ## Fail if the gallery is out of date with the goldens
	$(DART) run tool/gallery.dart --check

.PHONY: goldens-tooling
goldens-tooling: ## Test the golden runner and the playground gallery link (bash, node)
	bash tool/goldens/test-runner.sh
	node tool/check-gallery-link.mjs

# ---------------------------------------------------------------------------
# Run example app
# ---------------------------------------------------------------------------

.PHONY: run
run: ## Run the example app on the default device
	cd $(APP_DIR) && $(FLUTTER) run

.PHONY: run-android
run-android: ## Run the example app on Android
	cd $(APP_DIR) && $(FLUTTER) run -d android

.PHONY: run-ios
run-ios: ## Run the example app on iOS
	cd $(APP_DIR) && $(FLUTTER) run -d ios

.PHONY: run-web
run-web: ## Run the example app on Chrome
	cd $(APP_DIR) && $(FLUTTER) run -d chrome

.PHONY: run-macos
run-macos: ## Run the example app on macOS
	cd $(APP_DIR) && $(FLUTTER) run -d macos

# ---------------------------------------------------------------------------
# Recording demo gifs and clips (iOS Simulator)
# ---------------------------------------------------------------------------

.PHONY: record
record: ## Record booted iOS sim -> screenshots/$(NAME).gif (Ctrl+C to stop)
	@if [ -z "$(NAME)" ]; then \
		echo "usage: make record NAME=<slug>"; \
		echo "  e.g. make record NAME=1-issues-dock"; \
		exit 64; \
	fi
	./tool/record_gif.sh $(NAME)

.PHONY: clip
clip: ## Record booted iOS sim -> clips/$(NAME).mp4, 1080x1920 (Ctrl+C to stop)
	@if [ -z "$(NAME)" ]; then \
		echo "usage: make clip NAME=<slug> [MOV=path/to/input.mov]"; \
		echo "  e.g. make clip NAME=1-issues-dock"; \
		exit 64; \
	fi
	./tool/record_clip.sh "$(NAME)" $(if $(MOV),"$(MOV)")

# ---------------------------------------------------------------------------
# Build example app
# ---------------------------------------------------------------------------

.PHONY: build-apk
build-apk: ## Build release APK
	cd $(APP_DIR) && $(FLUTTER) build apk --release

.PHONY: build-appbundle
build-appbundle: ## Build release Android App Bundle
	cd $(APP_DIR) && $(FLUTTER) build appbundle --release

.PHONY: build-ios
build-ios: ## Build release iOS app (no codesign)
	cd $(APP_DIR) && $(FLUTTER) build ios --release --no-codesign

.PHONY: build-web
build-web: ## Build release web bundle
	cd $(APP_DIR) && $(FLUTTER) build web --release

.PHONY: build-macos
build-macos: ## Build release macOS app
	cd $(APP_DIR) && $(FLUTTER) build macos --release

.PHONY: build-linux
build-linux: ## Build release Linux app
	cd $(APP_DIR) && $(FLUTTER) build linux --release

.PHONY: build-windows
build-windows: ## Build release Windows app
	cd $(APP_DIR) && $(FLUTTER) build windows --release

# ---------------------------------------------------------------------------
# Publishing the package
# ---------------------------------------------------------------------------

.PHONY: publish-dry-run
publish-dry-run: ## Validate the package for pub.dev without publishing
	cd $(PKG_DIR) && $(FLUTTER) pub publish --dry-run

.PHONY: publish
publish: ## Publish the package to pub.dev
	cd $(PKG_DIR) && $(FLUTTER) pub publish

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

.PHONY: clean
clean: ## Clean build artifacts in package and app
	cd $(PKG_DIR) && $(FLUTTER) clean
	cd $(APP_DIR) && $(FLUTTER) clean

.PHONY: distclean
distclean: clean ## Clean + remove pub caches and lockfiles
	rm -rf $(APP_DIR)/.dart_tool $(PKG_DIR)/.dart_tool
	rm -f $(APP_DIR)/pubspec.lock $(PKG_DIR)/pubspec.lock
