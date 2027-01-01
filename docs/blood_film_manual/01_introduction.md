# Introduction

**Blood Film** (`hfilm` / `hfilm_ui`) is a native Blood GPU non-linear video editing studio written in the Blood programming language (`0.0.29`), inspired by **Adobe Premiere Pro**, **DaVinci Resolve**, and **Final Cut Pro**. It combines a broadcast three-point editing workflow, exact integer tick math, linear-light color grading and scopes, stereo audio mixing and DSP, open interchange formats, and an agent-first OSchema RPC backend for the Hero ecosystem and PoraUI.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hfilm` is one of them.

<!-- mdbooklet:image width="100%" align="center" caption="Blood Film Edit workspace in Light Broadcast theme with Media Bin, Source Monitor, Program Monitor, Multi-Track Timeline, and Vertical Stereo VU Meter." -->
![Blood Film Edit workspace in Light Broadcast theme](img/timeline_light.png)

## Two-Binary Architecture

Blood Film ships as two native binaries over the same pure-Blood editing engine:

| Binary / Mode | Entry Point | Use Case |
|---|---|---|
| Native GPU Studio (`hfilm_ui`) | `ui/` (`hfilm_ui.main`) | Interactive desktop NLE on PoraUI with Desktop Menus, Media Bin, Source & Program Monitors, Multi-Track Timeline, Lumetri Color & Scopes, Audio Mixer & DSP Rack, Export Workspace, Command Palette, `--scene`/`--snap`, and `--debug` |
| Headless RPC Backend (`hfilm --server`) | `server/` (`film_server.main`) | Zero-GUI OSchema binary RPC daemon (`project`, `timeline`, `render`, `system` domains) on `rpc_bin.sock` |
| Headless CLI (`hfilm <cmd>`) | `server/` (`film_server.main`) | Scripted batch editing, frame rendering, WAV mixing, EDL/FCPXML/OTIO interchange, and AI-agent automation |

## Key Capabilities

- **Exact integer tick time base:** 254,016,000,000 ticks per second divides evenly by every cinema, PAL, and NTSC frame rate (23.976, 24, 25, 29.97, 30, 50, 59.94, 60 fps) and every standard audio sample rate (8 kHz to 192 kHz), preventing timeline drift.
- **Non-destructive multi-track timeline and three-point editing:** Video tracks (`V1`, `V2`, ...) and audio tracks (`A1`, `A2`, ...) maintain sorted, non-overlapping clip invariants across Insert (`,`), Overwrite (`.`), Lift (`;`), Extract (`'`), Razor Split (`C`), Ripple Trim (`Q`/`W`), Close Gap, transitions, and keyframed motion.
- **6-section Lumetri Color grading and GPU scopes:** Powered by Blood's first-party `color` package — Basic Correction, 8 Creative Looks, RGB Tone Curves, 3 GPU Color Wheels (Shadows/Midtones/Highlights), HSL Secondary with Show Key Matte, Vignette geometry, plus live GPU Luma Waveform and Vectorscope.
- **Audio Mixer, Per-Track DSP Rack, and Broadcast VU Meter:** Master stereo bus with `-14 LUFS` normalization, track automation (`Read`/`Latch`/`Touch`/`Write`), 3-band parametric EQ, High-Pass filter, Compressor, True-Peak Limiter, Reverb, Delay, constant-power crossfades, and a docked vertical stereo VU meter with `M`/`S`/`I`/`TP` loudness readouts.
- **Open interchange and delivery:** Native `.bfilm` ZIP/JSON project bundles, PNG/JPEG/BMP/lossless FFV1 frames, PNG image sequences, 16-bit PCM WAV mixes, CMX 3600 EDL (export and import), FCPXML 1.10, OpenTimelineIO (`Timeline.1`), Markers CSV, and SRT/WebVTT captions.

## Quick Start

```bash
# Build and install both hfilm (backend) and hfilm_ui (desktop window),
# restart the backend daemon, and open the native GPU studio:
make run

# Or run checks and tests first:
make test-libs && make test-server && make test-app

# Launch the desktop studio directly on a specific project:
hfilm_ui --project demo.bfilm

# Headless CLI workflow:
hfilm new demo.bfilm --demo --fps 24
hfilm info --project demo.bfilm
hfilm frame --project demo.bfilm --at 00:00:03:00 --out frame.png
hfilm edl --project demo.bfilm --out cut.edl
```

## Light and Dark Broadcast Themes

Blood Film supports both a crisp **Light** studio theme and a deep charcoal **Dark** broadcast grading theme. Switch at any time via the header sun/moon button, `View -> Light/Dark Appearance`, or the Command Palette (`⌘K` -> `Toggle Dark / Light Theme`).

<!-- mdbooklet:image width="100%" align="center" caption="Blood Film Edit workspace in Dark Broadcast theme for low-glare grading and long editing sessions." -->
![Blood Film Edit workspace in Dark Broadcast theme](img/timeline_dark.png)

Light or dark is one setting for all Blood windows, kept in `~/.config/hero-blood/theme.env` (`THEME_DARK=true` or `false`). Switch it in any of them and the open ones follow within a second.

New to Blood Film? Continue directly to [Your First Cut in 5 Minutes](01_walkthrough.md) for a step-by-step hands-on project walkthrough, or jump to [Architecture](02_architecture.md) and [Timeline and Editing](03_timeline_and_editing.md).
