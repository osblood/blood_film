# Blood Film (`hfilm`)

Native non-linear video editor written in [Blood](https://blood-lang.org), porting the architecture and core NLE workflows of [FilmCraft](https://github.com/storytold/filmcraft) onto Blood's first-party media packages (`timeline`, `color`, `image`, `audio`, `ffv1`, `zip`) and the GPU-accelerated PoraUI desktop toolkit.

## Highlights

- **Exact integer tick timing (`lib/film_time`):** 254,016,000,000 ticks/second divides cleanly by every standard broadcast frame rate (23.976, 24, 25, 29.97, 30, 50, 59.94, 60 fps) and audio sample rate, with SMPTE NDF/DF timecode parsing & formatting, snapping, and eased keyframe tracks.
- **Multi-track NLE model (`lib/film_project`):** Video and audio tracks, non-overlapping clips, razor split, head/tail trim, ripple delete, transitions (Cross Dissolve, Dip to Black/White, Wipes, Fades), keyframed transform/opacity/volume, color grading parameters, markers, and snapshot-based Undo/Redo history.
- **Linear-light CPU renderer & audio mixer (`lib/film_render`):** Procedural generators (SMPTE color bars, gradients, checker, solid mattes, 5x7 bitmap title cards), still image decoding (`image`), linear-light grading pipeline (`color`: Exposure, White Balance, Contrast, Lift/Gamma/Gain, Saturation/Vibrance, monotone cubic Curves, `.cube` 3D LUTs, creative look presets), transitions, luma waveform scopes, stereo audio track mixing with equal-power pan and soft-clip limiting (`audio`), and PNG/JPEG/BMP/FFV1/WAV encoding.
- **Project & interchange formats (`lib/film_io`):** Native `.bfilm` (ZIP-bundled or plain JSON), CMX 3600 EDL export & import, FCPXML 1.10 export, OpenTimelineIO (OTIO) JSON export, and image-sequence rendering.
- **Command-driven engine (`lib/film_engine`):** JSON command registry (`Session.execute`) shared by the desktop UI, headless CLI (`hfilm exec`, `hfilm run`), and AI agents.
- **Unified binary (`hfilm`):** Launches the native PoraUI GPU desktop studio (Program Monitor, Media Bin, Multi-Track Timeline, Color Grading & Audio Inspectors, Light/Dark themes, `--scene`/`--snap`, `--debug`) and provides headless CLI subcommands (`info`, `new`, `frame`, `render`, `edl`, `fcpxml`, `exec`, `run`, `commands`).

## Quick Start

```bash
make check      # type-check, lint, and run all unit + UI harness tests
make build      # build target/hfilm
make install    # install hfilm into ~/hero/bin
make snap       # capture headless PNG snapshots in target/snaps/
make docs-check # validate and strictly build docs/blood_film_manual/
```

### CLI Examples

```bash
hfilm new demo.bfilm --demo --fps 24
hfilm info --project demo.bfilm --json
hfilm frame --project demo.bfilm --at 00:00:02:00 --out frame.png
hfilm edl --project demo.bfilm --out cut.edl
hfilm render --project demo.bfilm --format wav --out mix.wav
hfilm commands
```

## Documentation

See the full manual in [docs/blood_film_manual/](docs/blood_film_manual/).

## License & Attribution

Licensed under Apache-2.0 (see [LICENSE](LICENSE)). Credits and upstream attribution to `storytold/filmcraft` are in [NOTICE](NOTICE).
