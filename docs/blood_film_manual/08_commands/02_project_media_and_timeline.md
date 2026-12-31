# Project, Media & Timeline Commands

This page documents all 27 registered `film_engine` commands for project lifecycle, media bins, tracks, clips, transitions, keyframes, transport, undo/redo history, markers, and captions.

## Project Commands (`project.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `project.new` | `project` | `{"name"?:str, "fps"?:str, "width"?:u32, "height"?:u32, "sample_rate"?:u32}` | Create a new empty project (defaults: `"Untitled Film"`, `24` fps, `1280×720`, `48000` Hz) and return `ProjectInfo` |
| `project.demo` | `project` | `{}` | Load the built-in multi-track Apollo Demo Cut sequence and return `ProjectInfo` |
| `project.info` | `project` | `{}` | Return structured `ProjectInfo` (name, sequence, dimensions, fps, duration/playhead TC, track/clip/marker counts, undo/redo state) |
| `project.open` | `project` | `{"path":str}` | Open a `.bfilm` ZIP archive or `.json` project file from disk and return `ProjectInfo` |
| `project.save` | `project` | `{"path":str}` | Save the active project to a `.bfilm` ZIP bundle or plain `.json` file |

### Example: Creating and Inspecting a Project

```bash
hfilm exec --demo project.new '{"name":"Launch Trailer","fps":"24","width":1920,"height":1080}' --save-as trailer.bfilm
hfilm exec --project trailer.bfilm project.info '{}'
```

## Media & Track Commands (`media.*`, `track.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `media.add` | `media` | `{"name":str, "kind"?:str, "seconds"?:f64, "path"?:str, "title"?:str, "subtitle"?:str, "tone_hz"?:f64, "bin"?:str}` | Add a generator, title card, still image, or audio clip to the Media Bin; returns `{"media_id": u64}` |
| `track.add` | `track` | `{"kind"?:"video"\|"audio", "name":str}` | Append a new video or audio track to the active sequence; returns `{"track_id": u64}` |
| `track.set` | `track` | `{"track":str, "muted"?:bool, "solo"?:bool, "visible"?:bool, "volume_db"?:f64, "pan"?:f64}` | Configure track mute, solo, visibility (video), gain (`-60..+12 dB`), or stereo pan (`-1.0..+1.0`) |

Supported `media.add` `kind` values (default `"gradient"`, default duration `4.0` seconds, default bin `"Master"`):

- **Video generators:** `bars` (`color_bars`, `colorbars`), `gradient`, `solid` (`matte`), `checker`, `title` (`graphic`)
- **External stills:** `image` (`still`, `image_file`) with `path`
- **Audio sources:** `tone` (`audio_tone`) with `tone_hz` (default `440.0`), `wav` (`audio_wav`) with `path`

### Example: Adding Media and Configuring Tracks

```bash
hfilm exec --project trailer.bfilm media.add '{"name":"Opening Title","kind":"title","seconds":3.5,"title":"BLOOD FILM","subtitle":"Native GPU NLE"}' --save
hfilm exec --project trailer.bfilm track.add '{"kind":"video","name":"V3"}' --save
hfilm exec --project trailer.bfilm track.set '{"track":"A1","volume_db":-3.5,"pan":0.0,"muted":false}' --save
```

## Clip, Transition & Keyframe Commands (`clip.*`, `transition.*`, `keyframe.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `clip.add` | `clip` | `{"track"?:str, "media_id":u64, "start"?:str, "duration"?:str, "label"?:str}` | Place a media item onto a track (defaults: `track="V1"`, `start=playhead`, `duration=media duration`, `label="blue"`); returns `{"clip_id": u64}` |
| `clip.split` | `clip` | `{"clip_id"?:u64, "at"?:str}` | Split a specific clip (returns `{"new_clip_id": u64}`) or razor-split all unlocked clips at `at` (defaults to playhead; returns `{"created": u64}`) |
| `clip.trim` | `clip` | `{"clip_id":u64, "start":str, "duration":str, "ripple"?:bool}` | Trim a clip to a new timeline `start` and `duration`, optionally rippling downstream clips (`ripple=true`) |
| `clip.move` | `clip` | `{"clip_id":u64, "start":str}` | Move a clip to a new timeline start position |
| `clip.remove` | `clip` | `{"clip_id":u64, "ripple"?:bool}` | Delete a clip from its track; when `ripple=true`, shifts downstream clips left to close the gap |
| `clip.select` | `clip` | `{"clip_id":u64}` | Set the active selected clip ID in the session |
| `clip.transform` | `clip` | `{"clip_id":u64, "pos_x"?:f64, "pos_y"?:f64, "scale"?:f64, "rotation_deg"?:f64, "opacity"?:f64}` | Set clip spatial transform (`scale` clamped `0.05..8.0`, `rotation_deg` `-360..360`, `opacity` `0.0..1.0`) |
| `transition.set` | `clip` | `{"clip_id":u64, "kind":str, "frames"?:i64, "side"?:"in"\|"out"}` | Attach an incoming or outgoing transition (defaults: `frames=12`, `side="in"`) |
| `keyframe.set` | `animation` | `{"clip_id":u64, "param":"opacity"\|"scale"\|"volume_db", "at":str, "value":f64}` | Insert or update a linear keyframe at local clip offset `at` (`opacity` `0..1`, `scale` `0.05..8.0`, `volume_db` `-60..+18`) |

Supported `transition.set` `kind` values: `none` (`cut`), `dissolve` (`cross_dissolve`), `dip_black` (`dip_to_black`), `dip_white` (`dip_to_white`), `wipe_left`, `wipe_right`, `wipe_up`, `wipe_down`, `fade_in`, `fade_out`.

### Example: Editing, Transforming, and Keyframing Clips

```bash
hfilm exec --project trailer.bfilm clip.add '{"track":"V1","media_id":1,"start":"00:00:00:00","duration":"00:00:03:12"}' --save
hfilm exec --project trailer.bfilm clip.split '{"clip_id":2,"at":"00:00:01:12"}' --save
hfilm exec --project trailer.bfilm transition.set '{"clip_id":3,"kind":"dissolve","frames":12,"side":"in"}' --save
hfilm exec --project trailer.bfilm clip.transform '{"clip_id":3,"scale":1.08,"opacity":0.95}' --save
hfilm exec --project trailer.bfilm keyframe.set '{"clip_id":3,"param":"opacity","at":"00:00:00:00","value":0.0}' --save
hfilm exec --project trailer.bfilm keyframe.set '{"clip_id":3,"param":"opacity","at":"00:00:00:18","value":1.0}' --save
```

## Transport, History, Markers & Captions Commands (`transport.*`, `edit.*`, `marker.*`, `markers.*`, `captions.*`)

| Command ID | Category | Parameters | Description |
|---|---|---|---|
| `transport.seek` | `transport` | `{"at"?:str}` | Move the sequence playhead to `at` (defaults to `00:00:00:00`) and return `{"playhead_tc": str}` |
| `transport.step` | `transport` | `{"frames"?:i64}` | Step the playhead forward or backward by `frames` (default `1`) and return `{"playhead_tc": str}` |
| `transport.markIn` | `transport` | `{"at"?:str}` | Set sequence Mark In at `at` (defaults to current playhead) and return `{"mark_in": i64}` |
| `transport.markOut` | `transport` | `{"at"?:str}` | Set sequence Mark Out at `at` (defaults to current playhead) and return `{"mark_out": i64}` |
| `edit.undo` | `edit` | `{}` | Restore the previous project snapshot; returns `{"undone": str \| null}` |
| `edit.redo` | `edit` | `{}` | Re-apply the most recently undone snapshot; returns `{"redone": str \| null}` |
| `marker.add` | `timeline` | `{"name":str, "at"?:str, "color"?:str, "comment"?:str}` | Add a named colored marker at `at` (defaults: `at=playhead`, `color="green"`); returns `{"marker_id": u64}` |
| `markers.exportCsv` | `timeline` | `{"path"?:str}` | Export sequence markers as CSV to `path` (returns `{"path", "bytes"}`) or inline as `{"csv": str}` |
| `captions.exportSrt` | `captions` | `{"path"?:str}` | Export sequence captions as SubRip SRT to `path` or inline as `{"srt": str}` |
| `captions.exportVtt` | `captions` | `{"path"?:str}` | Export sequence captions as WebVTT to `path` or inline as `{"vtt": str}` |

### Example: Navigating, Marking, and Exporting Captions

```bash
hfilm exec --demo transport.seek '{"at":"00:00:02:00"}'
hfilm exec --demo transport.step '{"frames":12}'
hfilm exec --demo marker.add '{"name":"Beat Drop","at":"00:00:02:12","color":"cyan","comment":"Sync title card"}'
hfilm exec --demo markers.exportCsv '{"path":"target/markers.csv"}'
hfilm exec --demo captions.exportSrt '{"path":"target/subtitles.srt"}'
hfilm exec --demo captions.exportVtt '{"path":"target/subtitles.vtt"}'
```
