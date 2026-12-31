# Color, Audio & Export Commands

This page documents the remaining 10 `film_engine` commands for linear-light color grading, visual effects, audio mixdown, and delivery/interchange exports, followed by the complete `hfilm` headless CLI subcommand reference.

## Color Grading Commands (`color.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `color.grade` | `color` | `{"clip_id":u64, "exposure"?:f64, "contrast"?:f64, "saturation"?:f64, "temperature"?:f64, "tint"?:f64, "vibrance"?:f64, "lift"?:f64, "gamma"?:f64, "gain"?:f64}` | Enable and adjust linear-light color grading controls on a clip |
| `color.preset` | `color` | `{"clip_id":u64, "preset":str}` | Apply one of the eight built-in creative color look presets to a clip |
| `color.reset` | `color` | `{"clip_id":u64}` | Reset a clip's `ColorGrade` back to neutral identity |

Parameter clamping ranges for `color.grade`:

- `exposure`: `-4.0..+4.0` stops
- `contrast`: `0.2..2.0`
- `saturation`: `0.0..2.5`
- `temperature`: `2000.0..12000.0` K
- `tint` / `vibrance`: `-1.0..+1.0`
- `lift`: `-0.5..+0.5` (applied uniformly to R/G/B lift)
- `gamma` / `gain`: `0.2..3.0` (applied uniformly to R/G/B gamma or gain)

Supported `color.preset` values: `none` (`natural`), `cinema_warm` (`warm`), `noir_mono` (`noir`, `bw`), `teal_orange`, `vintage_fade` (`vintage`), `vivid_pop` (`vivid`), `bleach_bypass` (`bleach`), and `cinema_teal` (`cinema`).

### Example: Applying a Look and Fine-Tuning Exposure

```bash
hfilm exec --demo color.preset '{"clip_id":7,"preset":"teal_orange"}'
hfilm exec --demo color.grade '{"clip_id":7,"exposure":0.35,"contrast":1.12,"saturation":1.08,"temperature":5800.0}'
hfilm exec --demo color.reset '{"clip_id":7}'
```

## Visual Effects Commands (`clip.effects`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `clip.effects` | `effects` | `{"clip_id":u64, "vignette"?:f64, "blur"?:f64, "sharpen"?:f64, "chroma_key"?:bool, "chroma_tolerance"?:f64}` | Configure optical effects and green-screen chroma keying on a clip |

Clamping ranges: `vignette` (`0.0..1.0`), `blur` (`0.0..6.0`), `sharpen` (`0.0..1.0`), `chroma_tolerance` (`0.05..0.65`).

```bash
hfilm exec --demo clip.effects '{"clip_id":7,"vignette":0.25,"sharpen":0.3,"chroma_key":false}'
```

## Audio Mixing & Track Routing

Audio mixing in `film_engine` combines track-level routing, clip-level volume automation, and master stereo WAV rendering:

- **Track gain, pan, mute, and solo:** Use `track.set` (see [Project, Media & Timeline Commands](02_project_media_and_timeline.md)) with `volume_db` (`-60..+12 dB`), `pan` (`-1.0..+1.0`), `muted`, and `solo`.
- **Volume automation keyframes:** Use `keyframe.set` with `param: "volume_db"` (`-60..+18 dB`) at local clip offsets.
- **Stereo WAV mixdown:** Use `export.audio` below to render the full multi-track mix through `film_render.mix_audio` with equal-power panning and soft-clip master limiting.

## Export & Interchange Commands (`export.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `export.frame` | `export` | `{"path":str, "at"?:str, "width"?:u32, "height"?:u32}` | Render a single composited Program frame to PNG, JPEG, BMP, or lossless FFV1 (format inferred from extension) |
| `export.sequence` | `export` | `{"dir":str, "ext"?:str, "start_frame"?:i64, "end_frame"?:i64, "width"?:u32, "height"?:u32}` | Render a numbered image sequence into `dir`; returns `{"dir": str, "frames": u64}` |
| `export.audio` | `export` | `{"path":str}` | Mix all active audio tracks to a 16-bit PCM stereo WAV file; returns `{"path": str, "bytes": u64}` |
| `export.edl` | `export` | `{"path"?:str}` | Export sequence as CMX 3600 EDL (writes to `path` or returns inline `{"edl": str}`) |
| `export.fcpxml` | `export` | `{"path"?:str}` | Export sequence as FCPXML 1.10 (writes to `path` or returns inline `{"fcpxml": str}`) |
| `export.otio` | `export` | `{"path"?:str}` | Export sequence as OpenTimelineIO (`Timeline.1`) JSON (writes to `path` or returns inline OTIO JSON) |

### Example: Rendering Stills, Audio, and NLE Interchange

```bash
hfilm exec --demo export.frame '{"path":"target/hero.png","at":"00:00:01:12","width":1280,"height":720}'
hfilm exec --demo export.sequence '{"dir":"target/seq","end_frame":24,"width":640,"height":360}'
hfilm exec --demo export.audio '{"path":"target/mix.wav"}'
hfilm exec --demo export.edl '{"path":"target/cut.edl"}'
hfilm exec --demo export.fcpxml '{"path":"target/cut.fcpxml"}'
hfilm exec --demo export.otio '{"path":"target/cut.otio"}'
```

## Headless CLI Subcommands (`hfilm`)

The `hfilm` binary (`server/cli.blood`) exposes 10 headless subcommands alongside the standard Hero service lifecycle flags:

<!-- mdbooklet:avoid-break-start -->
| Subcommand | Synopsis | Description |
|---|---|---|
| `hfilm new` | `hfilm new <out.bfilm> [--name NAME] [--fps 24\|25\|29.97\|30\|60] [--width W] [--height H] [--demo]` | Create a new empty `.bfilm` project or seed it with the built-in `--demo` sequence |
| `hfilm info` | `hfilm info [--project PATH \| --demo] [--json]` | Print project, sequence, resolution, frame rate, duration, playhead, track, clip, and marker summary |
| `hfilm frame` | `hfilm frame [--project PATH \| --demo] --at <TC\|SEC\|FRAME> --out <file.png\|jpg\|bmp\|ffv1> [--width W] [--height H]` | Render one composited Program frame to PNG, JPEG, BMP, or lossless FFV1 |
| `hfilm render` | `hfilm render [--project PATH \| --demo] --out <dir_or_wav> [--format png-seq\|wav] [--max-frames N] [--width W] [--height H]` | Render a numbered PNG image sequence or a 16-bit stereo WAV audio mix |
| `hfilm edl` | `hfilm edl [--project PATH \| --demo] [--out file.edl] [--import file.edl --fps 24 --save-as out.bfilm]` | Export CMX 3600 EDL or import an existing EDL into a `.bfilm` project |
| `hfilm fcpxml` | `hfilm fcpxml [--project PATH \| --demo] [--out file.fcpxml]` | Export the active sequence as FCPXML 1.10 |
| `hfilm otio` | `hfilm otio [--project PATH \| --demo] [--out file.otio]` | Export the active sequence as OpenTimelineIO JSON |
| `hfilm exec` | `hfilm exec [--project PATH \| --demo] <cmd_id> [json_params] [--save \| --save-as out.bfilm]` | Run one registered `film_engine` command and print its JSON output |
| `hfilm run` | `hfilm run [--project PATH \| --demo] <script.jsonl> [--save \| --save-as out.bfilm]` | Execute a newline-delimited JSON command script in order |
| `hfilm commands` | `hfilm commands [filter] [--json]` | List all 37 registered engine commands (optionally filtered or formatted as JSON) |
<!-- mdbooklet:avoid-break-end -->

### Service Daemon Flags

When invoked without a CLI subcommand, `hfilm` handles standard Hero daemon lifecycle flags:

- `hfilm --server [TEST_NAME]` — Run the headless OSchema binary RPC daemon in the foreground on `rpc_bin.sock`.
- `hfilm --start` / `--stop` / `--status` / `--health` / `--logs` — Manage the background daemon under `hero_proc`.
- `hfilm --meta` / `--version` — Emit embedded OSchema service metadata or binary version information.
