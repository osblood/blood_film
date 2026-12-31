# blood_film: native non-linear video editor in Blood (hfilm)
.DEFAULT_GOAL := help
BLOOD    ?= $(HOME)/.local/blood/blood
export PATH := $(dir $(BLOOD)):$(PATH)
ifeq ($(shell command -v clang >/dev/null 2>&1 || echo no),no)
  ifneq ($(wildcard $(HOME)/.local/blood-ui/bin/ui-clang),)
    export BLOOD_CC ?= $(HOME)/.local/blood-ui/bin/ui-clang
  endif
endif

include lib.mk

NAME     := hfilm
PROGRAM  := $(CURDIR)/target/$(NAME)
BIN      := $(or $(PATH_BIN),$(HOME)/hero/bin)
UI_HOME  ?= $(HOME)/.local/blood-ui
M        ?=
OWN      := app $(addprefix lib/,$(shell cat lib.own))

.PHONY: help build install check lint test snap docs-check run push

help: ## Show available targets
	@echo "$(NAME): $$(sed -n 's/^description *= *"\(.*\)"/\1/p' hero_repo.toml | head -1)"
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z][a-z0-9-]*:.*## / {printf "  make %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Build
build: libs ## Build the native Blood Film binary (target/hfilm)
	@[ -e package.lock ] || $(BLOOD) pkg lock
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hfilm.main target/$(NAME).new && mv -f target/$(NAME).new $(PROGRAM)

install: build ## Build and install hfilm into ~/hero/bin
	@mkdir -p $(BIN)
	@cp $(PROGRAM) $(BIN)/$(NAME).new && mv -f $(BIN)/$(NAME).new $(BIN)/$(NAME)

##@ Check and test
lint: libs ## Lint the app and all film_* libraries
	@for p in $(OWN); do $(BLOOD) lint $$p || exit 1; done

test: libs ## Run unit tests and hostless UI harness tests
	@$(BLOOD) test --guard $(OWN)

check: libs ## Type-check, lint, and test all packages
	@$(BLOOD) --all-errors check
	@$(MAKE) --no-print-directory lint
	@$(MAKE) --no-print-directory test

##@ Visual & Docs
snap: build ## Capture headless PNG screenshots of key editor scenes
	@mkdir -p target/snaps
	@for s in empty timeline color_grade audio_mix; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@$(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene timeline --theme light --size 1280x820 --snap target/snaps/timeline_light.png
	@python3 -c 'import pathlib, struct; files = ["target/snaps/empty_dark.png","target/snaps/timeline_dark.png","target/snaps/color_grade_dark.png","target/snaps/audio_mix_dark.png","target/snaps/timeline_light.png"]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG captures in target/snaps/")'

docs-check: ## Validate and strictly build the Blood Film manual with hdocs
	@hdocs check docs/blood_film_manual
	@hdocs build docs/blood_film_manual --strict

##@ Run
run: build ## Build and launch Blood Film
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM)

##@ Repo
push: check libs-pushed ## Commit and push via lab
	@lab repo push . -m "$(or $(M),Update blood_film)"
