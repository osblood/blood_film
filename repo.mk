# blood_film: headless OSchema binary RPC backend + CLI (`hfilm`, server/) and native GPU PoraUI window (`hfilm_ui`, ui/).
NAME     = hfilm
CONTRACT = blood_film
DIR      = server
PKG      = film_server
UI_HOME ?= $(if $(wildcard $(HOME)/.local/blood-ui-0.0.28),$(HOME)/.local/blood-ui-0.0.28,$(HOME)/.local/blood-ui)
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))

##@ Desktop Window (ui/)
.PHONY: ui app install-ui ui-run run-ui test-libs test-server test-app snap docs-check docs-build
ui: libs ## Build the native GPU desktop window in target/hfilm_ui
	@[ -e package.lock ] || $(BLOOD) pkg lock
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hfilm_ui.main target/hfilm_ui.new && mv -f target/hfilm_ui.new target/hfilm_ui

# The build farm runs `release` and then `app`, collecting target/hfilm and target/hfilm_ui.
app: ui

install-ui: ui ## Build and install hfilm_ui into ~/hero/bin
	@mkdir -p $(BIN) && cp target/hfilm_ui $(BIN)/hfilm_ui.new && mv -f $(BIN)/hfilm_ui.new $(BIN)/hfilm_ui

# `make install` builds and installs both hfilm (backend) and hfilm_ui (frontend).
install: install-ui

ui-run: ui ## Launch the desktop Blood Film window
	@exec $(wildcard $(UI_HOME)/bin/ui-run) target/hfilm_ui

# `make run` builds and installs both front and back, restarts the backend, and opens the UI window.
run: run-ui
run-ui: install ## Build front & back, restart hfilm, and open hfilm_ui
	@$(BIN)/$(NAME) --restart || true
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(BIN)/hfilm_ui

##@ Verification & Docs
test-libs: libs ## Run unit tests for all lib/film_* libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-server: gen ## Run unit tests for the headless OSchema RPC server
	@$(BLOOD) test --guard server

test-app: ui ## Run hostless PoraUI harness tests for hfilm_ui
	@if [ "$$(uname -s)" = Darwin ]; then $(BLOOD) test --guard ui; \
	else cd "target/window-$$(sed -n 's/.*toolchain: *"\([^"]*\)".*/\1/p' workspace.blood)" && $(BLOOD) test --guard ui; fi

snap: ui ## Capture headless PNG screenshots of key editor scenes (Dark + Light)
	@mkdir -p target/snaps
	@for s in empty timeline color_grade audio_mix export effects new_project export_modal shortcuts; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hfilm_ui --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@for s in timeline color_grade audio_mix export effects shortcuts; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hfilm_ui --scene $$s --theme light --size 1280x820 --snap target/snaps/$${s}_light.png || exit 1; \
	done
	@python3 -c 'import pathlib, struct; dark = ["empty","timeline","color_grade","audio_mix","export","effects","new_project","export_modal","shortcuts"]; light = ["timeline","color_grade","audio_mix","export","effects","shortcuts"]; files = [f"target/snaps/{s}_dark.png" for s in dark] + [f"target/snaps/{s}_light.png" for s in light]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} GPU-textured PNG captures in target/snaps/")'

docs-check: ## Validate manual processing order with hdocs
	@hdocs check docs/blood_film_manual

docs-build: ## Strictly build Blood Film manual (PDF + ebook)
	@hdocs build docs/blood_film_manual --strict
