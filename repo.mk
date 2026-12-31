# blood_film: two-program Hero NLE in Blood.
#   hfilm    (server/): headless OSchema binary RPC backend (--server) and CLI, zero UI/GPU deps.
#   hfilm_ui (ui/):     native GPU PoraUI desktop studio window (--scene/--snap, --debug).
NAME     = hfilm
CONTRACT = blood_film
DIR      = server
PKG      = film_server
UI_HOME ?= $(HOME)/.local/blood-ui
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))

##@ Desktop UI (ui/ -> hfilm_ui)
.PHONY: ui app install-ui test-libs test-app snap docs-check docs-build
ui: libs ## Build the native PoraUI desktop window (target/hfilm_ui)
	@[ -e package.lock ] || $(BLOOD) pkg lock
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hfilm_ui.main target/hfilm_ui.new && mv -f target/hfilm_ui.new target/hfilm_ui

# The build farm runs `release` then `app`, collecting target/hfilm and target/hfilm_ui.
app: ui

install-ui: ui ## Build and install hfilm_ui into ~/hero/bin
	@mkdir -p $(BIN) && cp target/hfilm_ui $(BIN)/hfilm_ui.new && mv -f $(BIN)/hfilm_ui.new $(BIN)/hfilm_ui

# `make install` installs both hfilm (standard recipe) and hfilm_ui.
install: install-ui

##@ Libraries, Visual & Docs
test-libs: libs ## Run unit tests for all lib/film_* libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-app: libs ## Run hostless UI harness tests for ui/
	@$(BLOOD) test --guard ui

snap: ui ## Capture headless PNG screenshots of key editor scenes
	@mkdir -p target/snaps
	@for s in empty timeline color_grade audio_mix export effects new_project export_modal shortcuts; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hfilm_ui --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@$(wildcard $(UI_HOME)/bin/ui-run) target/hfilm_ui --scene timeline --theme light --size 1280x820 --snap target/snaps/timeline_light.png
	@python3 -c 'import pathlib, struct; files = ["target/snaps/empty_dark.png","target/snaps/timeline_dark.png","target/snaps/color_grade_dark.png","target/snaps/audio_mix_dark.png","target/snaps/export_dark.png","target/snaps/effects_dark.png","target/snaps/new_project_dark.png","target/snaps/export_modal_dark.png","target/snaps/shortcuts_dark.png","target/snaps/timeline_light.png"]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} GPU-textured PNG captures in target/snaps/")'

docs-check: ## Validate manual processing order with hdocs
	@hdocs check docs/blood_film_manual

docs-build: ## Strictly build Blood Film manual (PDF + ebook)
	@hdocs build docs/blood_film_manual --strict
