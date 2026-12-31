# Architecture

Blood Film follows a strict layered workspace layout where every reusable editing, rendering, persistence, and command engine capability lives in a standalone library under `lib/`, while `app/` provides only the `hfilm` CLI dispatcher and PoraUI desktop window.

## Workspace Layering

```text
+-------------------------------------------------------------------+
| server/ (hfilm)   Headless OSchema RPC Backend + CLI (Zero GUI)   |
| ui/ (hfilm_ui)    PoraUI GPU Desktop Studio + --snap + --debug    |
+-------------------------------------------------------------------+
| lib/film_engine   Session, JSON Command Registry, JSONL Runner    |
+-------------------------------------------------------------------+
| lib/film_io       .bfilm ZIP/JSON, CMX 3600 EDL, FCPXML, OTIO     |
+-------------------------------------------------------------------+
| lib/film_render   CPU Compositor, Color Grading, Scopes, Audio    |
+-------------------------------------------------------------------+
| lib/film_project  Project, Sequence, Tracks, Clips, Edit Algebra  |
+-------------------------------------------------------------------+
| lib/film_time     Exact Ticks, FrameRate, SMPTE Timecode, Curves  |
+-------------------------------------------------------------------+
| Blood First-Party: timeline | color | image | audio | ffv1 | zip  |
| Shared Hero Libs:  rpcbin | command_line | poraui.* | ui_debug    |
+-------------------------------------------------------------------+
```

## Package Inventory

| Package | Path | Blood / Shared Dependencies | Responsibility |
|---|---|---|---|
| `film_time` | `lib/film_time` | `timeline` | Integer ticks (`254_016_000_000/s`), `FrameRate` presets, `TimeRange`, SMPTE NDF/DF timecode, snapping, and `KeyTrack` easing |
| `film_project` | `lib/film_project` | `film_time`, `color` | Document model (`Project`, `Sequence`, `Track`, `Clip`, `MediaItem`, `ColorGrade`, `Transform`, `AudioParams`, `Marker`), edit algebra, validation, `History`, and `Project.demo()` |
| `film_render` | `lib/film_render` | `film_time`, `film_project`, `color`, `image`, `audio`, `ffv1` | Procedural generators, 5x7 bitmap title cards, still image decoding, linear-light color grading, transitions, 64-column luma scopes, stereo audio mixer, and PNG/JPEG/BMP/FFV1/WAV encoders |
| `film_io` | `lib/film_io` | `film_time`, `film_project`, `film_render`, `zip` | `.bfilm` ZIP/JSON persistence, CMX 3600 EDL export & import, FCPXML 1.10 export, OTIO JSON export, image-sequence & WAV writers |
| `film_engine` | `lib/film_engine` | `film_time`, `film_project`, `film_render`, `film_io` | Unified `Session`, 31 typed JSON commands (`Session.execute`), and JSONL script runner (`Session.run_script`) |
| `film_server` | `server/` | `film_*`, `rpcbin`, `command_line` | Headless `hfilm` binary: OSchema RPC server (`--server`), Hero service lifecycle commands, and full headless CLI — zero UI/GPU dependencies |
| `hfilm_ui` | `ui/` | `film_*`, `ui`, `poraui.*`, `ui_debug`, `command_line`, `rpcbin` | Native GPU PoraUI desktop studio binary (`hfilm_ui`) with `--scene`/`--snap` capture and `--debug` live window hook |

## Design Principles

1. **Engine-first separation:** All state mutations go through pure library functions in `film_project` and `film_engine`. Neither editing algebra nor rendering depends on `ui` or PoraUI.
2. **Typed capabilities:** Libraries never call `provide { std.sys.Host }`; filesystem operations declare `needs { std.sys.Fs }` so unit tests run deterministically in memory under `provide { std.sys.MemFs }`.
3. **Copy-on-write snapshot history:** `History` stores full `Project` snapshots (bounded to 100 entries) before each edit so undo and redo are exact and atomic.
4. **Shared library mirroring:** Shared Hero and PoraUI libraries are mirrored into `lib/` via `lib.mk` (`make libs`) and kept out of Git, while the five `film_*` packages are listed in `lib.own` and tracked directly in Git.
5. **Dual-path Program Monitor:** Live windows upload composited RGBA frames to the GPU via `ui_debug.Wish` (`v.image`), while headless `--snap` captures and hostless tests render the exact `FrameBuffer` through scanline-merged quads on `v.canvas_static`.
