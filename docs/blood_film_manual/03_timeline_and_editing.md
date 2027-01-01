# Timeline and Editing

Blood Film models every clip position, duration, marker, caption, transition, and keyframe using exact integer ticks so multi-track edits remain frame-accurate at every cinema and broadcast frame rate.

## Desktop UI and Menu Bar

The top header bar reserves space for macOS window controls and exposes five desktop menus (`File`, `Edit`, `Clip`, `Sequence`, `View`), four workspace tabs (`Edit`, `Color`, `Audio`, `Export`), project/sequence telemetry, Undo/Redo, Shortcuts (`?`), Command Palette (`⌘K`), Light/Dark theme toggle, and Export (`⇧⌘E`).

| Menu | Key Actions |
|---|---|
| **File** | New Project (`⌘N`), Open Project (`⌘O`), Save Project As (`⌘S`), Import Media (`⌘I`), Export & Render (`⇧⌘E`), Export Markers CSV, Export Captions (SRT) |
| **Edit** | Undo (`⌘Z`), Redo (`⇧⌘Z`), Razor Split at Playhead, Ripple Delete Selected (`⌫`), Duplicate Selected Clip (`⌘D`), Lift (`;`), Extract (`'`), Command Palette (`⌘K`) |
| **Clip** | Toggle Clip Enabled, Ripple Trim Head (`Q`) / Tail (`W`), Add Cross Dissolve / Dip to Black, Apply Cinema Warm / Noir Mono Look, Reset Color Grade |
| **Sequence** | Play/Pause (`Space`), Jump to Start (`Home`), Jump to End (`End`), Mark In (`I`), Mark Out (`O`), Add Marker (`M`), Close Gap at Playhead, Normalize Audio Mix (by its peak) |
| **View** | Zoom Timeline In (`⌘+`) / Out (`⌘−`), Enable/Disable Timeline Snap (`S`), Link/Unlink A/V Selection, Keyboard Shortcuts (`?`), Light/Dark Appearance |

Switch between light and dark with the sun/moon button in the header, with `View -> Light/Dark Appearance`, or in the Command Palette (`⌘K` -> `Toggle Dark / Light Theme`). It is one setting for all Blood windows, kept in `~/.config/hero-blood/theme.env` (`THEME_DARK=true` or `false`). Switch it in any of them, and the open ones follow within a second.

## NLE Keyboard Shortcuts

Press `?` or click the keyboard icon in the header to open the built-in Shortcuts reference modal.

<!-- mdbooklet:image width="100%" align="center" caption="Built-in Keyboard Shortcuts modal listing transport, J/K/L shuttle, three-point editing, trim tools, and workspace hotkeys." -->
![Keyboard Shortcuts modal in Blood Film](img/shortcuts_light.png)

| Shortcut | Action |
|---|---|
| `Space` | Play / Pause |
| `J` / `K` / `L` | Shuttle Reverse / Stop / Forward (repeated `J` or `L` accelerates up to `±4×`) |
| `←` / `→` (`Shift` + `←`/`→`) | Step Playhead ±1 frame (±5 frames with `Shift`) |
| `Home` / `End` | Jump to Start / End of sequence |
| `I` / `O` | Set Mark In / Mark Out at playhead |
| `,` / `.` | Three-Point Insert (ripple) / Overwrite active source media at playhead |
| `;` / `'` | Lift (leave gap) / Extract (ripple close) In–Out range |
| `Q` / `W` | Ripple Trim Head / Tail of selected clip to playhead |
| `V` / `C` / `B` / `Y` / `H` / `T` | Select / Razor / Trim / Slip / Hand / Type tool |
| `M` | Add named Marker at playhead |
| `S` | Toggle Timeline Snap |
| `⌫` / `Delete` | Ripple Delete selected clip |
| `⌘Z` / `⇧⌘Z` | Undo / Redo |
| `⌘D` | Duplicate selected clip |
| `⌘K` | Open searchable Command Palette |
| `⌘N` / `⌘O` / `⌘S` / `⌘I` | New / Open / Save As / Import Media modal |
| `⇧⌘E` / `⌘M` | Open Export & Render Delivery modal |
| `⌘+` / `⌘−` | Zoom timeline in / out |

## Media Bin, Monitors, and Multi-Track Timeline

- **Left Docked Pane (`Bin | FX | Marks | Text | Hist`):** Browse the 3-column GPU-thumbnailed **Media Bin** with live search and one-click generators (`+ Bars`, `+ Title`, `+ Tone`, `Import…`), apply transitions/looks/optics from **FX**, jump to or export CSV from **Marks**, edit live titles and SRT/WebVTT captions in **Text**, or inspect the session undo journal in **Hist**.
- **Center Pane (`Source | Effect Controls | Audio Mixer`):** Preview any bin clip in the **Source Monitor** and cut it into the timeline with `Insert (,)` or `Overwrite (.)`, animate properties in **Effect Controls**, or mix audio in **Audio Mixer**.
- **Program Monitor:** Displays the live composited sequence frame with broadcast blue timecode, mini scrub ruler, and transport bar (`Mark In`, `Mark Out`, `Start`, `-1f`, `Play/Pause`, `+1f`, `End`, `Split`, `Mark`).
- **Multi-Track Timeline:** Vertical tool strip on the left (`V/C/B/Y/H/T`), timeline toolbar (`Snap`, `Link`, `Lift`, `Extract`, `Trim L/R`, `Close Gap`, `-1f/+1f` nudge, zoom, scrubber), timecode ruler with marker pins and In–Out work-area bar, filmstrip video tracks (`V2`, `V1`), waveform audio tracks (`A1`, `A2`), and the docked vertical Stereo Audio VU Meter on the right.

## Effect Controls, Keyframes, Titles, and Captions

Switching the left pane to **Text** and the center pane to **Effect Controls** exposes clip enable/duplicate/delete, Speed/Rate Stretch (`25%–400%`), Blend Modes (`Normal`, `Multiply`, `Screen`, `Overlay`, `Add`), a Keyframe Navigator (`◀ ◆ ▶`) with a live `poraui.line_chart` Keyframe Value Graph for Opacity/Scale/Pos X/Pos Y/Rotation, 4-side Crop, Blur/Sharpen/Chroma Key, incoming transitions, live Title Card text editing, and Captions (SRT/WebVTT import/export + Burn-In toggle).

<!-- mdbooklet:image width="100%" align="center" caption="Text/Titles and Captions browser alongside Effect Controls showing Blend Modes, Speed/Rate Stretch, and the live Keyframes Value Graph." -->
![Effect Controls, Keyframe Value Graph, Titles, and Captions](img/effects_light.png)

## Exact Integer Time Base

`film_time.TICKS_PER_SECOND` is `254_016_000_000`. Because every standard frame rate and audio sample rate (8 kHz to 192 kHz) divides this constant cleanly, frame and sample boundaries are exact integers:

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

### Document Invariants and Edit Algebra

`Project.validate()` enforces four strict invariants after edits and on file load:

1. Every clip has a non-negative `start_tick` and strictly positive `duration_ticks`.
2. Clips on any track are sorted in ascending `start_tick` order and never overlap (`next.start_tick >= prev.end_tick()`).
3. Every clip references an existing `media_id` in `project.media`.
4. Locked tracks reject mutating operations (`ProjectError`).

| Operation | API (`film_project`) | Behavior |
|---|---|---|
| Overwrite / Insert | `Project.add_clip` / `Project.insert_clip` | Overwrites overlapping clips or ripples downstream clips right |
| Lift / Extract | `Project.lift_or_extract` | Removes In–Out range leaving a gap (`Lift`) or closing it (`Extract`) |
| Razor split | `Project.split_clip` / `Project.razor_all` | Splits one clip or all unlocked clips spanning `split_tick` |
| Ripple Trim (`Q`/`W`) | `Project.ripple_trim_to_playhead` | Trims clip head or tail to playhead and ripples downstream clips |
| Close Gap | `Project.close_gap_at` | Closes the empty timeline gap under the playhead |
| Delete / Ripple Delete | `Project.remove_clip` | Removes a clip; when `ripple = true`, shifts downstream clips left |
| Keyframes | `film_time.KeyTrack` | Sorted `(tick, value, easing)` control points (`Linear`, `Hold`, `EaseIn`, `EaseOut`, `EaseInOut`, `Smooth`) |
| Undo / Redo | `History.record` / `undo` / `redo` | Snapshot stack up to 100 edits with human-readable action labels |
