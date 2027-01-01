# Your First Cut in 5 Minutes

This hands-on guide walks a first-time editor from launching Blood Film to delivering a graded, mixed, and exported cut in under five minutes. Every step uses the real menus, controls, and standard NLE shortcuts built into `hfilm_ui`.

## Step 1 — Launch Blood Film and Create or Open a Project

Start the native GPU studio from your terminal (or via `make run` inside the repository):

```bash
# Build, install hfilm + hfilm_ui, restart backend, and open the studio:
make run

# Or launch the installed desktop studio directly:
hfilm_ui
```

Blood Film opens directly into the preloaded **Apollo Demo Cut** (`1280×720 · 24 fps`) so you can scrub, cut, grade, and mix immediately. To start your own sequence from scratch:

1. Press `⌘N` (or choose `File -> New Project…`) to open the **New Project** modal.
2. Enter a **Project Name** (for example, `Launch Trailer`).
3. Pick a **Sequence Resolution** (`1080p HD`, `720p HD`, `4K UHD`, or `9:16 Vertical`), **Frame Rate** (`24 fps`, `29.97 DF`, `30 fps`, or `60 fps`), and **Audio Sample Rate** (`48 kHz Broadcast` or `44.1 kHz CD`).
4. Click **Create Project**, then press `⌘S` (`File -> Save Project As…`) whenever you want to save a portable `.bfilm` ZIP archive (or plain `.json`).

## Step 2 — Import Media or Add Built-In Generators

Populate your **Media Bin** (top-left pane, `Bin` tab) with external files or built-in broadcast generators:

- **One-click generators:** Click `+ Bars` (SMPTE color bars), `+ Title` (editable bitmap title card), or `+ Tone` (harmonic stereo audio bed) right in the Media Bin toolbar.
- **Import from disk (`⌘I`):** Click `Import…` (or `File -> Import Media…`) to scan a folder or enter a file path for `.png`, `.jpg`, `.bmp` stills or `.wav` stereo/mono audio clips, or generate a `Horizon Shot` directly from the modal.

## Step 3 — Load the Source Monitor and Cut with Three-Point Editing

Blood Film follows the classic broadcast **Source -> Program** three-point editing workflow:

1. Click any asset thumbnail in the **Media Bin** to load it into the **Source** monitor (top-center pane).
2. Preview the asset and optionally set source **In** and **Out** marks below the Source viewer.
3. Move the timeline playhead to where you want the shot to land (`Space` to play/pause, `J`/`K`/`L` to shuttle reverse/stop/forward, `←`/`→` to step frame by frame, or click the timecode ruler).
4. Press **`,` (Insert)** to splice the clip into the timeline and ripple downstream clips right, or **`.` (Overwrite)** to lay the clip over the playhead without shifting later clips.

## Step 4 — Refine the Cut: Split, Ripple Trim, and Dissolve

Once clips are on `V1`/`V2` and `A1`/`A2`, tighten the rhythm directly from the keyboard or timeline toolbar:

1. **Split a clip:** Park the playhead on the frame you want to cut and click **Split** (under the Program Monitor) or choose `Edit -> Razor Split at Playhead` (or press `C` for the Razor tool).
2. **Ripple Trim (`Q` / `W`):** Select a clip, park the playhead inside it, and press **`Q`** to trim its head to the playhead (closing the gap automatically) or **`W`** to trim its tail to the playhead.
3. **Add a transition:** Select the incoming clip and click `Clip -> Add Cross Dissolve` (or open **Effect Controls** -> `Dissolve`, `Dip Black`, or `Wipe`).
4. **Remove ranges and gaps:** Mark a timeline range with **`I`** (Mark In) and **`O`** (Mark Out), then press **`;`** (**Lift**, leaving a gap) or **`'`** (**Extract**, rippling everything closed). If an empty gap remains, park inside it and click **Close Gap** (`Sequence -> Close Gap at Playhead`).
5. **Experiment freely:** Every edit records an atomic snapshot—press **`⌘Z`** to Undo or **`⇧⌘Z`** to Redo (up to 100 steps), or inspect the session timeline in the **`Hist`** tab.

## Step 5 — Color Grade with Lumetri Scopes and Creative Looks

Click the **Color** tab in the top header to enter the 3-column grading studio. For critical color judgment, click the moon icon in the top-right bar to switch to the **Dark Broadcast** theme.

<!-- mdbooklet:image width="100%" align="center" caption="Color workspace in Dark Broadcast theme showing live Luma Waveform (IRE 0–100), YUV Vectorscope, Program Monitor, and 6-Section Lumetri Color panel." -->
![Color workspace in Dark Broadcast theme with Lumetri Scopes and Creative Looks](img/color_grade_dark.png)

1. Select a video clip on the timeline (for example, `Sunset Horizon` on `V1`) and verify **Master Grade** is switched on.
2. Expand **Creative Looks** and click a starting look (`Warm`, `Teal/Org`, `Noir`, `Vintage`, `Vivid`, `Bleach`, or `Cinema`), then dial **Look Intensity** and **Vibrance**.
3. Expand **Basic Correction** to balance **Temperature (K)**, **Exposure (stops)**, **Contrast**, **Highlights**, **Shadows**, and **Saturation** while watching the left-hand **Lumetri Scopes**:
   - **Waveform (Luma · IRE 0–100):** Keep highlights below `100%` and shadows above `0%` to avoid clipping; check the `Avg % · Pk %` chip in the scope header.
   - **Vectorscope (YUV Chroma):** Confirm color cast direction and ensure saturation stays clean around the center reticle.
4. Refine tonal shape with **RGB Curves**, push shadows/midtones/highlights with **Color Wheels & Match**, isolate a specific hue with **HSL Secondary** (toggle **Show Key Matte** to inspect the exact selection), or add subtle edge framing with **Vignette**.

## Step 6 — Mix the Sound

Click the **Audio** tab in the top header to open the **Audio Mixer** while keeping the Program Monitor, Timeline, and right-docked **Vertical Stereo VU Meter** visible:

1. Check the **Master Stereo Bus** peak readout (`dBFS`) and Left/Right bars at the top of the mixer.
2. On each audio track (`A1`, `A2`, ...), adjust **Gain (dB)** and **Pan**, use **`M`** (Mute) or **`S`** (Solo) to audition individual stems. The automation modes (`Read`, `Latch`, `Touch`, `Write`) can be chosen, and have no effect yet.
3. Click **DSP Rack** on a track and switch on the **Compressor** to make loud moments softer. The sliders of the **EQ** only make the whole track louder or softer today. **High-Pass Filter**, **True-Peak Limiter**, **Reverb** and **Delay** have no effect yet.
4. Click **Normalize -14 LUFS** on the Master Stereo Bus to bring the loudest peak near -14 dB. It does not measure loudness in LUFS yet, so check the result with another program before you send it to a broadcaster. In the docked **Vertical Stereo VU Meter** on the far right, `TP` is the loudest peak, which has to stay below 0. `M`, `S` and `I` all show the same average level.

## Step 7 — Export Your Finished Cut

Press **`⇧⌘E`** (or **`⌘M`**, or click the blue **Export** button in the top-right corner) to open the **Export & Render Delivery** modal from any workspace—or click the **Export** workspace tab for a full-screen preview and quality controls.

<!-- mdbooklet:image width="100%" align="center" caption="Quick Export & Render Delivery modal in Dark Broadcast theme supporting still frames, lossless FFV1, PNG sequences, WAV mixes, EDL, FCPXML, OTIO, and .bfilm archives." -->
![Export and Render Delivery modal in Dark Broadcast theme](img/export_modal_dark.png)

1. Pick your **Delivery Format / Interchange**:
   - **Stills and video:** `PNG Frame`, `JPEG`, `FFV1` (lossless intra-frame), or `PNG Seq` (numbered frame sequence).
   - **Audio:** `WAV Mix` (48 kHz 16-bit PCM stereo master).
   - **NLE interchange and archive:** `CMX 3600 EDL`, `FCPXML` (1.10), `OTIO` (OpenTimelineIO `Timeline.1`), or `.bfilm` (portable ZIP project archive).
2. Choose **Resolution** (`Seq`, `1080p`, `720p`, or `4K`) and **Range** (`Entire Cut` or `In–Out`).
3. Set the **Output File / Directory Path** (for example, `target/my_cut.edl` or `target/hero_frame.png`) and click **Export Now**. A confirmation toast reports the written file and byte size.

## Essential J/K/L and NLE Shortcut Cheat Sheet

Press **`?`** at any time to open the interactive shortcuts card, or **`⌘K`** to search every studio action from the Command Palette.

<!-- mdbooklet:avoid-break-start -->
| Task | Shortcut | Notes |
|---|---|---|
| Play / Pause | `Space` | Toggles real-time timeline playback |
| Shuttle Reverse / Stop / Forward | `J` / `K` / `L` | Tap `J` or `L` repeatedly to accelerate up to `±4×` |
| Step Frame (±1 / ±5 frames) | `←` / `→` (`Shift` + `←`/`→`) | Frame-accurate scrubbing on exact integer ticks |
| Jump to Sequence Start / End | `Home` / `End` | Moves playhead to `00:00:00:00` or sequence tail |
| Mark In / Mark Out | `I` / `O` | Defines active range for Lift, Extract, and In–Out export |
| Insert / Overwrite Clip | `,` / `.` | Cuts active Media Bin / Source clip at playhead |
| Lift / Extract In–Out Range | `;` / `'` | Removes range leaving gap (`;`) or rippling closed (`'`) |
| Ripple Trim Head / Tail | `Q` / `W` | Trims selected clip edge directly to playhead |
| Tools (Select/Razor/Trim/Slip/Hand/Type) | `V` / `C` / `B` / `Y` / `H` / `T` | Switches active timeline cursor tool |
| Add Marker / Toggle Snap | `M` / `S` | Drops named marker at playhead; toggles magnetic snap |
| Duplicate / Ripple Delete Clip | `⌘D` / `⌫` | Copies selected clip or ripple-deletes it |
| Undo / Redo / Command Palette | `⌘Z` / `⇧⌘Z` / `⌘K` | Full snapshot history and searchable command runner |
| New / Open / Save / Import / Export | `⌘N` / `⌘O` / `⌘S` / `⌘I` / `⇧⌘E` | Standard desktop project and delivery dialogs |
<!-- mdbooklet:avoid-break-end -->

## Troubleshooting First-Time Issues

| Symptom | Likely Cause | Fix |
|---|---|---|
| Color or Effect Controls pane says *No clip selected* | Playhead is over a clip, or you switched tracks, without clicking the clip itself | Click the target video clip bar on `V1` or `V2` so its selection border highlights |
| Edit operation is rejected on a track | The track's lock icon is enabled | Click the padlock icon in the track header (`V1`/`V2`/`A1`/`A2`) to unlock it |
| Exported WAV mix is silent or missing a stem | An audio track is muted (`M`), or another track is soloed (`S`) | Open **Audio** workspace and verify `M`/`S` states on `A1` and `A2` |
| The theme changes by itself, or you want to script it | All Blood windows share `~/.config/hero-blood/theme.env` | Use the header moon/sun icon, or set `THEME_DARK=true` or `false` in that file |
| Need batch or headless rendering without opening a window | `hfilm_ui` is the desktop GPU window; `hfilm` is the zero-GUI backend/CLI | Use `hfilm frame`, `hfilm render`, `hfilm edl`, `hfilm exec`, or `hfilm --server` |
| Opening an external `.bfilm` project from CLI | Launch argument passes a project file directly | Run `hfilm_ui --project path/to/show.bfilm` |
