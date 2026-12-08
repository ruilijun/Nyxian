# ---------------------------------------------------------------------------
# Translation build (fast path).
#
# Upstream `make all` compiles the whole IDE including its bundled LLVM
# toolchain: roughly five hours on GitHub's macOS runners, and it needs a full
# Xcode install to even start. None of that is needed just to add a language.
#
# This file replaces `all` with a three step job that finishes in minutes:
#   1. dylib    compile i18n/*.m into libnxzh.dylib (UIKit + Foundation only)
#   2. inject   download the official Nyxian.ipa and graft the dylib into it
#   3. package  repack Payload/ into Nyxian.ipa
#
# The untouched upstream targets live in Makefile.orig.
# ---------------------------------------------------------------------------

SHELL := /bin/bash

VERSION          ?= 0.11.4
OFFICIAL_IPA_URL ?= https://github.com/emexlab/Nyxian/releases/download/$(VERSION)/Nyxian.ipa
IPAFILE          := Nyxian.ipa
BUILD            := build
SDK              := $(shell xcrun --sdk iphoneos --show-sdk-path)
SOURCES          := $(wildcard i18n/*.m)
DYLIB            := $(BUILD)/libnxzh.dylib

.PHONY: all dylib official inject package clean

all: dylib official inject package
	@echo "==> $(IPAFILE) ready"

dylib:
	@echo "==> compiling translation dylib"
	@mkdir -p $(BUILD)
	xcrun --sdk iphoneos clang -arch arm64 -arch arm64e \
		-dynamiclib -O2 -fobjc-arc \
		-isysroot $(SDK) -miphoneos-version-min=16.0 \
		-Wno-unused-command-line-argument \
		-install_name @executable_path/Frameworks/libnxzh.dylib \
		-o $(DYLIB) $(SOURCES) \
		-framework UIKit -framework Foundation
	@lipo -info $(DYLIB)

official:
	@echo "==> fetching official Nyxian.ipa $(VERSION)"
	@mkdir -p $(BUILD)
	@if [ ! -f $(BUILD)/official.ipa ]; then \
		curl -L --fail --retry 3 -o $(BUILD)/official.ipa "$(OFFICIAL_IPA_URL)"; \
	fi
	@rm -rf $(BUILD)/Payload
	@cd $(BUILD) && unzip -q official.ipa
	@ls $(BUILD)/Payload

inject:
	@echo "==> injecting dylib into the app bundle"
	@python3 -m venv $(BUILD)/venv
	@$(BUILD)/venv/bin/pip install --quiet --disable-pip-version-check lief
	@$(BUILD)/venv/bin/python i18n/inject.py $(BUILD)/Payload/Nyxian.app $(DYLIB)
	@if command -v ldid >/dev/null 2>&1; then \
		ldid -S $(BUILD)/Payload/Nyxian.app/Frameworks/libnxzh.dylib; \
		ldid -S $(BUILD)/Payload/Nyxian.app/Nyxian; \
		echo "==> ad-hoc signed"; \
	else \
		echo "==> ldid missing, bundle stays unsigned"; \
	fi

package:
	@echo "==> packaging"
	@rm -f $(IPAFILE)
	@cd $(BUILD) && zip -qry ../$(IPAFILE) Payload
	@ls -l $(IPAFILE)

clean:
	@rm -rf $(BUILD) $(IPAFILE)
