# Development and Testing

Blood Film verifies correctness at four levels: pure library unit tests, hostless UI workflow harness tests, headless GPU snapshot captures, and end-to-end CLI smoke tests.

## Standard Makefile Targets

| Target | Command | What It Verifies |
|---|---|---|
| `make libs` | Mirrors shared packages from `../blood_lib` and `../poraui` | Keeps `lib/` synchronized without committing mirrors to Git |
| `make gen` | `oschema gen` + `oschema meta` + `stamp` | Regenerates `server/gen/*_api.blood`, `all-domains.blood`, and embedded `carried.*` metadata |
| `make check` | `gen`, `gen-check`, `lint`, `test`, `blood check` | Verifies schemas, linting, type checking, and all unit/RPC/UI tests |
| `make build` / `make release` | `blood build film_server.main -o target/hfilm` | Builds the zero-GUI headless RPC backend & CLI (`target/hfilm`) |
| `make ui` | `build_window.py hfilm_ui.main target/hfilm_ui` | Builds the native GPU PoraUI desktop window (`target/hfilm_ui`) |
| `make install` | Atomic install of both `hfilm` and `hfilm_ui` | Installs both programs into `~/hero/bin` |
| `make snap` | `hfilm_ui --scene <name> --theme <dark\|light> --size 1280x820 --snap ...` | Renders and validates PNG captures in `target/snaps/` |
| `make docs-check` / `make docs-build` | `hdocs check` and `hdocs build --strict` | Validates manual structure, links, and PDF/ebook generation |

## Test Coverage Matrix

### Library & RPC Unit Tests (`blood test --guard`)

- **`lib/film_time/time_tests.blood`:** Exact tick divisibility across frame rates, SMPTE NDF and 29.97 drop-frame round-trips (including 10-minute non-drop boundaries), `TimeRange` overlaps/unions, snapping, easing curves, and `timeline.Timebase` interop.
- **`lib/film_project/project_tests.blood`:** Demo sequence invariants, razor splits, overwrite splitting, ripple delete shifting, snapshot Undo/Redo stack, color presets, and JSON serialization round-trips.
- **`lib/film_render/render_tests.blood`:** SMPTE color bar pixel verification, PNG/JPEG/BMP encoding, bit-exact lossless FFV1 encode/decode round-trip, Exposure/NoirMono/`.cube` 3D LUT pixel checks, multi-track compositing with scopes, and stereo WAV audio mixing with mute/solo verification.
- **`lib/film_io/io_tests.blood`:** `.bfilm` ZIP and JSON round-trips, CMX 3600 EDL export and re-import preserving clips, transitions, and markers, FCPXML 1.10 and OTIO JSON export structure, and `MemFs` file save/load/render checks.
- **`lib/film_engine/engine_tests.blood`:** Command registry completeness, full `Session.execute` edit/grade/export/undo/redo workflow, and JSONL batch execution via `Session.run_script`.
- **`server/rpc_tests.blood`:** Direct `.Live` layer tests across all four OSchema domains (`project`, `timeline`, `render`, `system`) verifying caller auth enforcement, multi-project lifecycle, editing, grading, PNG/WAV/EDL/FCPXML rendering, scopes, undo, close, and `ping`/`health`.

### Hostless UI Harness Tests (`ui/app_tests.blood`)

Using `poraui.scene.Harness` without opening a display window, `ui/app_tests.blood` drives the real `Model`, `draw`, and `on` functions and checks **both** model state and `speak()` accessibility text across:

- Transport frame stepping (`+1f`), razor split at playhead, and Undo restoration.
- Adding a Color Bars generator from the Media Bin into an empty project.
- Switching to the Color workspace, applying the `Noir` look preset, and verifying live pixel changes in `preview`.
- Toggling between Dark and Light themes.
- Toggling audio track mute in the Audio workspace and checking stereo peak meters.

### Headless Visual Captures (`make snap`)

`hfilm_ui` exposes five deterministic scenes via `--list-scenes`: `timeline`, `empty`, `color_grade`, `audio_mix`, and `export`. `make snap` renders dark and light captures at `1280x820` into `target/snaps/` and asserts valid PNG headers, non-trivial payload sizes, and expected pixel dimensions.

### Live Window Automation (`--debug`)

Because `hfilm_ui` runs its interactive window through `ui_debug.run_with_window`, agents and QA scripts can launch `hfilm_ui --debug test_film` to inspect the accessibility tree, click controls, check layout faults, and capture live screenshots without a physical display.
