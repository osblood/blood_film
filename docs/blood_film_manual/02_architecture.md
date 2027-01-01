# Architecture

Blood Film follows a strict layered workspace layout where every reusable editing, rendering, persistence, and command engine capability lives in a standalone library under `lib/`, while `server/` provides the zero-GUI `hfilm` RPC daemon and CLI and `ui/` provides the native GPU `hfilm_ui` desktop studio.

## Workspace Layering

Every runtime entry point sits cleanly above the same five pure-Blood libraries and Blood's first-party media codecs:

```mindmap
# Blood Film
- Entry Binaries
  - hfilm (Headless RPC & CLI)
  - hfilm_ui (PoraUI GPU Studio)
  - --snap Captures & --debug API
- Core Pure-Blood Libraries
  - film_time (254.016B ticks/s)
  - film_project (Model & Edit Algebra)
  - film_render (Color, Scopes & Audio)
  - film_io (.bfilm, EDL, FCPXML, OTIO)
  - film_engine (Session & JSONL)
- First-Party Blood Packages
  - timeline, color, image
  - audio, ffv1, zip
- Shared Hero & UI Stack
  - rpcbin & command_line
  - poraui.* & ui_debug
```

## Subsystem Capability Breakdown

Blood Film ships native support for broadcast frame rates, multi-stage linear-light color grading, per-track audio controls, delivery formats, and headless visual verification without external plugins or ffmpeg wrappers. Of the six audio controls in the chart, the compressor works, the EQ changes only the volume, and the others have no effect or hardly any yet: see [Colour and audio](04_color_and_audio.md):

```chart
type  = "bar"
title = "Blood Film Built-In Capabilities by Subsystem"
x     = ["Frame Rates", "Lumetri Stages", "Creative Looks", "Audio Controls", "Export Formats", "Snap Scenes"]

[[series]]
name = "Built-In Count"
data = [8, 6, 8, 6, 9, 9]
```

## Package Inventory

| Package & Path | Blood / Shared Dependencies | Responsibility |
|---|---|---|
| `film_time` (`lib/film_time`) | `timeline` | Integer ticks (`254_016_000_000/s`), `FrameRate` presets, `TimeRange`, SMPTE NDF/DF timecode, snapping, and `KeyTrack` easing |
| `film_project` (`lib/film_project`) | `film_time`, `color` | Document model (`Project`, `Sequence`, `Track`, `Clip`, `MediaItem`, `ColorGrade`, `Transform`, `AudioParams`, `TrackDsp`, `Caption`, `Marker`), edit algebra, validation, `History`, and `Project.demo()` |
| `film_render` (`lib/film_render`) | `film_time`, `film_project`, `color`, `image`, `audio`, `ffv1` | Procedural generators, 5x7 bitmap title cards, still image decoding, linear-light color grading (6 Lumetri stages), transitions, luma waveform and vectorscope analysis, stereo audio mixer with a compressor, and PNG/JPEG/BMP/FFV1/WAV encoders |
| `film_io` (`lib/film_io`) | `film_time`, `film_project`, `film_render`, `zip` | `.bfilm` ZIP/JSON persistence, CMX 3600 EDL export and import, FCPXML 1.10 export, OTIO JSON export, Markers CSV, SRT/WebVTT captions, image-sequence and WAV writers |
| `film_engine` (`lib/film_engine`) | `film_time`, `film_project`, `film_render`, `film_io` | Unified `Session`, typed JSON command registry (`Session.execute`), and JSONL script runner (`Session.run_script`) |
| `film_server` (`server/`) | `film_*`, `rpcbin`, `command_line` | Headless `hfilm` binary: OSchema RPC server (`--server`), Hero service lifecycle commands, and full headless CLI — zero UI/GPU dependencies |
| `hfilm_ui` (`ui/`) | `film_*`, `ui`, `poraui.*`, `ui_debug`, `command_line`, `rpcbin` | Native GPU PoraUI desktop studio binary (`hfilm_ui`) with Elm-style `Model`/`draw`/`on`, GPU texture uploads, `--scene`/`--snap` capture, and `--debug` live automation |

## UI Module Layout (`ui/`)

| File | Responsibility |
|---|---|
| `main.blood` | Entry point, `--project` loader, the shared light/dark setting (`command_line.Shade`), playback tick loop, and `ui_debug.run_with_window` |
| `model.blood` | `Model`, `Msg`, `ActiveModal`, `DiskOp`, `SCENES`, `apply_msg`, `run_pending_disk_op`, and Command Palette |
| `window.blood` | Root `ui.App<Msg>` implementation, Top Header, Left/Middle/Program panes, Export workspace, Multi-Track Timeline, and Hint Bar |
| `menus.blood` | Desktop menu bar (`File`, `Edit`, `Clip`, `Sequence`, `View`), `poraui.popover` dropdowns, and `declare_keys` NLE shortcuts |
| `modals.blood` | PoraUI modals (`NewProject`, `OpenProject`, `SaveProject`, `ImportMedia`, `ExportModal`, `Shortcuts`), Command Palette, and Toast Region |
| `panels_edit.blood` | Effect Controls (Blend Modes, Keyframes and `poraui.line_chart` Value Graph, Crop, Speed), Audio Mixer and DSP Rack, and Text/Titles/Captions browser |
| `panels_color.blood` | 3-column Color workspace: Lumetri Scopes, Program Monitor, and 6-section Lumetri Color panel with RGB Tone Curve chart |
| `monitor.blood` | GPU image helper, monitor mini-scrubbers, timeline timecode ruler canvas, and docked vertical Stereo Audio VU Meter |
| `textures.blood` | Procedural GPU texture generators (thumbnails, phosphor waveform, circular vectorscope, RGB color wheels, audio waveforms) and `ui_debug.Wish` texture upload queue |
| `capture.blood` | Headless GPU-textured offscreen `--scene` / `--snap` capture pipeline |
| `theme.blood` | Exact linear sRGB `StudioPalette` and PoraUI `ThemeDocument` for Dark and Light broadcast themes |

## Design Principles

1. **Engine-first separation:** All state mutations go through pure library functions in `film_project` and `film_engine`. Neither editing algebra nor rendering depends on `ui` or PoraUI.
2. **Typed capabilities:** Libraries never call `provide { std.sys.Host }`; filesystem operations declare `needs { std.sys.Fs }` so unit tests run deterministically in memory under `provide { std.sys.MemFs }`.
3. **Copy-on-write snapshot history:** `History` stores full `Project` snapshots (bounded to 100 entries) before each edit so undo and redo are exact and atomic.
4. **Shared library mirroring:** Shared Hero and PoraUI libraries are mirrored into `lib/` via `lib.mk` (`make libs`) and kept out of Git, while the five `film_*` packages are listed in `lib.own` and tracked directly in Git.
5. **Unified GPU texture pipeline:** Both live desktop windows (`ui_debug.Wish`) and headless `--snap` captures (`upload_all_textures`) upload full-resolution RGBA framebuffers as `ui.ImageId` GPU textures for the Program Monitor, Source Monitor, Media Bin thumbnails, timeline filmstrips, scopes, color wheels, and waveforms, while hostless `poraui.scene.Harness` tests verify the exact same `Model`, `draw`, and `on` logic without a GPU window.
