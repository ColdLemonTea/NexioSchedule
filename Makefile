.DEFAULT_GOAL := help
.PHONY: help check debug release

-include signing.mk
SIGNING_ENVIRONMENT ?=
VERSION_CODE ?=
VERSION_NAME ?=

GRADLE_VERSION_ARGS := $(if $(VERSION_CODE),-PVERSION_CODE=$(VERSION_CODE),) $(if $(VERSION_NAME),-PVERSION_NAME=$(VERSION_NAME),)

JAVA_HOME ?= /opt/android-studio/jbr
ANDROID_HOME ?= $(HOME)/Android/Sdk
export JAVA_HOME ANDROID_HOME
export PATH := $(JAVA_HOME)/bin:$(PATH)

GRADLE := ./gradlew --no-daemon --no-configuration-cache --max-workers=4 --console=plain

help:
	@printf '%s\n' \
		'make check    Run KMP purity check, shared unit tests, desktop compile, and debug build' \
		'make debug    Build Android debug APK' \
		'make release  Build signed Android release APK via 1Password Environment'

check:
	$(GRADLE) checkKmpPurity :core:check :ui-shared:check :desktopApp:compileKotlinJvm :androidApp:assembleDebug

debug:
	$(GRADLE) :androidApp:assembleDebug

release:
	@test -n "$(SIGNING_ENVIRONMENT)" || { printf '%s\n' 'Set SIGNING_ENVIRONMENT in signing.mk or on the make command line.' >&2; exit 1; }
	op run --environment="$(SIGNING_ENVIRONMENT)" -- $(GRADLE) :androidApp:assembleRelease $(GRADLE_VERSION_ARGS)
