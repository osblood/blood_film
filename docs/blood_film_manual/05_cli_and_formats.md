# Export, CLI, and Interchange Formats

Every rendering, delivery, project, editing, and interchange action in Blood Film works identically from the **Export** workspace / modal in `hfilm_ui` and headlessly from the shell using `hfilm`.

## Export Workspace and Delivery Modal

Switch to the **Export** tab in `hfilm_ui` (or press `⇧⌘E` / `⌘M` from any workspace for the quick Export modal) to choose a delivery destination, inspect the composited Program frame, configure output resolution (`Sequence`, `1080p`, `720p`, `4K`), select sequence range (`Entire Sequence` or `In–Out Range`), adjust quality, and trigger rendering.

<!-- mdbooklet:image width="100%" align="center" caption="Export workspace displaying the nine built-in Destinations, live Program frame preview, sequence metadata badges, and Export Settings." -->
![Export workspace with Destinations, Program frame preview, and Export Settings](img/export_light.png)

Nine delivery and interchange destinations are built in:

1. **PNG Still Frame** (`.png`)
2. **JPEG Still Frame** (`.jpg`)
3. **FFV1 Lossless Frame** (`.ffv1`)
4. **PNG Image Sequence** (directory of `frame_000000.png`...)
5. **WAV Stereo Audio** (16-bit PCM `.wav`)
6. **CMX 3600 EDL** (`.edl`)
7. **FCPXML 1.10** (`.fcpxml`)
8. **OpenTimelineIO** (`.otio`)
9. **Blood Film Archive** (`.bfilm` ZIP bundle)

In addition, **Markers CSV** (`File -> Export Markers CSV`) and **Captions** (`SRT` / `WebVTT` via `File` or the `Text` tab) can be exported directly from the studio.

## Headless CLI Subcommands

| Command | Synopsis | Purpose |
|---|---|---|
| `hfilm new` | `hfilm new <out.bfilm> [--name NAME] [--fps 24\|25\|29.97\|30\|60] [--width W] [--height H] [--demo]` | Create a blank or demo `.bfilm` project archive |
| `hfilm info` | `hfilm info [--project PATH \| --demo] [--json]` | Print project metadata, resolution, FPS, duration, track, clip, and marker counts |
| `hfilm frame` | `hfilm frame [--project PATH \| --demo] --at <TC\|SEC\|FRAME> --out <file.png\|jpg\|bmp\|ffv1> [--width W] [--height H]` | Render a single composited Program frame to PNG, JPEG, BMP, or lossless FFV1 |
| `hfilm render` | `hfilm render [--project PATH \| --demo] --out <dir_or_wav> [--format png-seq\|wav] [--max-frames N]` | Export a numbered PNG image sequence (`frame_000000.png`...) or a stereo 16-bit WAV audio mix |
| `hfilm edl` | `hfilm edl [--project PATH \| --demo] [--out file.edl]` | Export sequence V1 and markers as CMX 3600 EDL |
| `hfilm edl --import` | `hfilm edl --import <in.edl> [--fps 24] [--save-as out.bfilm]` | Import a CMX 3600 EDL into a Blood Film project |
| `hfilm fcpxml` | `hfilm fcpxml [--project PATH \| --demo] [--out file.fcpxml]` | Export sequence timeline as FCPXML 1.10 |
| `hfilm otio` | `hfilm otio [--project PATH \| --demo] [--out file.otio]` | Export sequence tracks and clips as OpenTimelineIO (`Timeline.1`) JSON |
| `hfilm exec` | `hfilm exec [--project PATH \| --demo] <cmd_id> [json_params] [--save-as out.bfilm]` | Execute a single registered engine command and print JSON output |
| `hfilm run` | `hfilm run [--project PATH \| --demo] <script.jsonl> [--save-as out.bfilm]` | Execute a sequence of newline-delimited JSON commands |
| `hfilm commands` | `hfilm commands [filter] [--json]` | List registered engine commands and parameter schemas |

## Try It with the Demo Project

```bash
hfilm new demo.bfilm --demo --fps 24
hfilm info --project demo.bfilm
hfilm frame --project demo.bfilm --at 00:00:03:00 --out frame.png
hfilm edl --project demo.bfilm --out cut.edl
```

## End-to-End CLI Pipeline Example

```bash
# 1. Create a 24 fps HD project
hfilm new show.bfilm --name "Launch Cut" --fps 24

# 2. Add media, place clips, split, grade, and mark using engine commands
hfilm exec --project show.bfilm media.add '{"name":"Bars","kind":"bars","seconds":4.0}' --save
hfilm exec --project show.bfilm clip.add '{"track":"V1","media_id":6,"start":"00:00:00:00","duration":"00:00:04:00"}' --save
hfilm exec --project show.bfilm color.preset '{"clip_id":7,"preset":"cinema_warm"}' --save
hfilm exec --project show.bfilm marker.add '{"name":"Hero Frame","at":"00:00:01:12","color":"amber"}' --save

# 3. Render still frame, export EDL, and inspect summary
hfilm frame --project show.bfilm --at 00:00:01:12 --out hero.png --width 640 --height 360
hfilm edl --project show.bfilm --out show.edl
hfilm info --project show.bfilm --json
```

## Batch Automation with JSONL (`hfilm run`)

Write one JSON command per line (lines starting with `#` are ignored):

```json
{"id":"transport.seek","params":"{\"at\":\"00:00:04:00\"}"}
{"id":"clip.split","params":"{\"at\":\"00:00:04:00\"}"}
{"id":"marker.add","params":"{\"name\":\"Act Break\",\"color\":\"cyan\"}"}
{"id":"export.edl","params":"{\"path\":\"cut.edl\"}"}
```

Run the script against a project and save the modified timeline:

```bash
hfilm run --demo edits.jsonl --save-as edited.bfilm
```

## Supported File and Interchange Formats

| Format | Direction | Implementation Details |
|---|---|---|
| `.bfilm` (ZIP bundle) | Read / Write | ZIP archive (`zip.Archive`) containing `manifest.json`, pretty-printed `project.json`, and `sequence.edl` |
| `.json` | Read / Write | Plain UTF-8 JSON representation of `film_project.Project` (auto-detected on load) |
| CMX 3600 `.edl` | Export / Import | `TITLE:`, `FCM:` (NDF/DF), `C`/`D`/`W001`/`W002` events, `* FROM CLIP NAME:`, `* EFFECT NAME:`, and `* LOC:` markers |
| FCPXML 1.10 `.fcpxml` | Export | `<resources>` format and assets, `<spine>` `<asset-clip>` timeline with rational frame durations, and `<marker>` elements |
| OpenTimelineIO `.otio` | Export | `Timeline.1` / `Stack.1` / `Track.1` / `Clip.2` JSON with `RationalTime.1` source ranges |
| PNG / JPEG / BMP | Read / Write | Still image import and single-frame / image-sequence rendering via Blood `image` |
| FFV1 `.ffv1` | Encode / Decode | Lossless RGBA8 intra-frame video packets via Blood `ffv1` |
| WAV `.wav` | Read / Write | 16-bit PCM stereo mix export and WAV clip decoding via Blood `audio` |
| Markers `.csv` & Captions `.srt`/`.vtt` | Read / Write | Timeline marker CSV export and SRT/WebVTT subtitle export and import |
