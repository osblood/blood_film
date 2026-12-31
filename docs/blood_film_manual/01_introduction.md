# Introduction

**Blood Film** (`hfilm`) is a native non-linear video editor (NLE) written in the Blood programming language (`0.0.28`), porting the layered editing architecture, exact tick math, color grading pipeline, interchange formats, and agent-first command model of [FilmCraft](https://github.com/storytold/filmcraft) onto the Hero ecosystem and PoraUI.

## Purpose and Scope

Blood Film ships as two native binaries over the same pure-Blood editing engine:

| Binary / Mode | Entry Point | Use Case |
|---|---|---|
| Headless RPC Backend (`hfilm --server`) | `server/` (`film_server.main`) | Zero-GUI OSchema binary RPC daemon (`project`, `timeline`, `render`, `system` domains) on `rpc_bin.sock` |
| Headless CLI (`hfilm <cmd>`) | `server/` (`film_server.main`) | Scripted batch editing, frame rendering, WAV mixing, EDL/FCPXML/OTIO interchange, and AI-agent automation |
| Native GPU Studio (`hfilm_ui`) | `ui/` (`hfilm_ui.main`) | Interactive desktop editing on PoraUI with Program Monitor, Media Bin, Multi-Track Timeline, Color Grading & Scopes, Audio Mixer, Export, `--scene`/`--snap`, and `--debug` |

## Key Capabilities

- **Exact integer tick time base:** 254,016,000,000 ticks per second divides evenly by every cinema, PAL, and NTSC frame rate (23.976, 24, 25, 29.97, 30, 50, 59.94, 60 fps) and every standard audio sample rate (8 kHz to 192 kHz), preventing timeline drift.
- **Non-destructive multi-track timeline:** Video tracks (`V1`, `V2`, ...) and audio tracks (`A1`, `A2`, ...) maintain sorted, non-overlapping clip invariants across overwrite placement, razor splits, head/tail trims, ripple deletes, and transitions.
- **Linear-light color grading and scopes:** Powered by Blood's first-party `color` package — Exposure, White Balance (Kelvin/Tint), Contrast, Lift/Gamma/Gain wheels, Saturation/Vibrance, monotone cubic Curves, `.cube` 3D LUTs, creative presets, and a live 64-column Luma Waveform Scope.
- **Stereo audio mixing:** Powered by Blood's `audio` package — keyframed clip gain, track volume/pan/mute/solo, equal-power panning, anti-click edge fades, soft-clip master limiting, stereo peak/RMS metering, and 16-bit PCM WAV export.
- **Open interchange and archive formats:** Native `.bfilm` ZIP/JSON project bundles, CMX 3600 EDL export and import, FCPXML 1.10 export, OpenTimelineIO (`Timeline.1`) JSON export, plus PNG, JPEG, BMP, and lossless FFV1 frame encoding.

## Quick Start

```bash
# Build and verify everything
make check
make install

# Create a seeded demo project and inspect it
hfilm new demo.bfilm --demo --fps 24
hfilm info --project demo.bfilm

# Render a composited frame and export an EDL
hfilm frame --project demo.bfilm --at 00:00:03:00 --out frame.png
hfilm edl --project demo.bfilm --out cut.edl

# Launch the native GPU desktop studio
hfilm --project demo.bfilm
```

See [Architecture](02_architecture.md) for the library layering and [CLI and Formats](05_cli_and_formats.md) for the complete command reference.
