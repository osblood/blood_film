# Timeline and Editing

Blood Film models every clip position, duration, marker, transition, and keyframe using exact integer ticks so multi-track edits remain frame-accurate at every cinema and broadcast frame rate.

## Exact Integer Time Base

`film_time.TICKS_PER_SECOND` is `254_016_000_000`. Because every standard frame rate and audio sample rate divides this constant cleanly, frame and sample boundaries are exact integers:

| Preset | Rational Rate | Ticks per Frame | Timecode Base | Drop-Frame |
|---|---|---|---|---|
| `FPS_23_976` | `24000 / 1001` | `10_594_584_000` | 24 | No |
| `FPS_24` | `24 / 1` | `10_584_000_000` | 24 | No |
| `FPS_25` | `25 / 1` | `10_160_640_000` | 25 | No |
| `FPS_29_97` | `30000 / 1001` | `8_475_667_200` | 30 | Yes (`;`) |
| `FPS_30` | `30 / 1` | `8_467_200_000` | 30 | No |
| `FPS_50` | `50 / 1` | `5_080_320_000` | 50 | No |
| `FPS_59_94` | `60000 / 1001` | `4_237_833_600` | 60 | Yes (`;`) |
| `FPS_60` | `60 / 1` | `4_233_600_000` | 60 | No |

### SMPTE Timecode Rules

- **Non-drop-frame (`HH:MM:SS:FF`):** Colon separator, monotonic frame numbering.
- **Drop-frame (`HH:MM:SS;FF`):** Semicolon separator for 29.97 fps (drops frames `:00` and `:01` at the start of every minute except every tenth minute) and 59.94 fps (drops 4 frames per non-tenth minute).
- **Flexible CLI time arguments:** `film_time.parse_time_arg` accepts SMPTE timecode (`00:00:02:12`), frame counts (`48f`), or decimal seconds (`2.5`).

## Document Structure and Invariants

A `Project` owns a flat `media` bin (`Vec<MediaItem>`) and one or more `Sequence` instances. Each `Sequence` maintains separate `video_tracks` (`V1`, `V2`, ...) and `audio_tracks` (`A1`, `A2`, ...), sorted `markers`, `playhead_tick`, and optional `mark_in` / `mark_out` bounds.

`Project.validate()` enforces four strict invariants after edits and on file load:

1. Every clip has a non-negative `start_tick` and strictly positive `duration_ticks`.
2. Clips on any track are sorted in ascending `start_tick` order and never overlap (`next.start_tick >= prev.end_tick()`).
3. Every clip references an existing `media_id` in `project.media`.
4. Locked tracks reject mutating operations (`ProjectError`).

## Non-Linear Edit Operations

| Operation | API (`film_project`) | Behavior |
|---|---|---|
| Overwrite placement | `Project.add_clip` / `Track.place_overwrite` | Places a new clip at `start_tick`, trimming or splitting any existing clip it overlaps |
| Razor split | `Project.split_clip` / `Project.razor_all` | Splits one clip (or all unlocked clips spanning `split_tick`) into two contiguous clips, preserving `source_in_tick` offset |
| Trim | `Project.trim_clip` | Adjusts `start_tick`, `source_in_tick`, and `duration_ticks`; when `ripple = true`, shifts downstream clips by the end delta |
| Move | `Project.move_clip` | Relocates a clip to a new `start_tick` on its track using overwrite semantics |
| Delete / Ripple Delete | `Project.remove_clip` | Removes a clip; when `ripple = true`, closes the resulting gap by shifting downstream clips left |
| Transitions | `Clip.transition_in` / `transition_out` | Attaches `CrossDissolve`, `DipToBlack`, `DipToWhite`, `WipeLeft`, `WipeRight`, `WipeUp`, `WipeDown`, `FadeIn`, or `FadeOut` |
| Keyframes | `film_time.KeyTrack` | Sorted `(tick, value, easing)` control points supporting `Linear`, `Hold`, `EaseIn`, `EaseOut`, `EaseInOut`, and `Smooth` interpolation for opacity, scale, position, and audio volume |
| Undo / Redo | `History.record` / `undo` / `redo` | Snapshot stack up to 100 edits with human-readable action labels |

## Desktop Editing Workflow

In the **Edit** workspace of `hfilm`:

- Use the **Media Bin** on the left to add procedural generators (`+ Bars`, `+ Title`, `+ Tone`) or place existing items onto the timeline (`+`).
- Use the **Program Monitor** transport bar to jump to `Start`, step `-1f` / `+1f`, toggle `Play` / `Pause`, set `In` and `Out` marks, execute `Split` at the playhead, or drop a timeline `Mark`.
- Select any clip directly on the **Multi-Track Timeline** to inspect and adjust its Opacity, Scale, incoming Transition, or run `Ripple Delete Clip` from the **Clip Inspector**.
