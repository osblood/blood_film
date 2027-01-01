# Color Grading and Audio Mixing

Blood Film renders video frames and mixes multi-track audio deterministically in pure Blood using Blood's first-party `color`, `image`, `ffv1`, and `audio` packages.

## Lumetri Color Workspace and Scopes

The **Color** workspace provides a dedicated 3-column grading studio: **Lumetri Scopes** on the left (GPU phosphor Luma Waveform over IRE 0–100 + circular YUV Vectorscope), a large **Program Monitor** in the center, and the **6-Section Lumetri Color** panel on the right.

<!-- mdbooklet:image width="100%" align="center" caption="Lumetri Color grading workspace in Light theme with live GPU Luma Waveform, Vectorscope, Program Monitor, and Creative Looks controls." -->
![Lumetri Color grading workspace with Waveform, Vectorscope, and Creative Looks](img/color_grade_light.png)

### 6-Section Linear-Light Pipeline

Every video clip carries a `ColorGrade` struct evaluated in linear light (`color.Rgb.from_srgb_u8` -> stages -> `to_srgb_u8`). Each of the six Lumetri sections has its own on/off bypass switch and collapsible disclosure:

| Section | Controls | Backing Primitive |
|---|---|---|
| 1. **Basic Correction** | Temperature (`3500–9000 K`), Tint, Exposure (`-2..+2` stops), Contrast, Highlights, Shadows, Whites, Blacks, Saturation | `color.white_balance`, `color.exposure`, linear contrast/tonal curves |
| 2. **Creative Looks** | 8 built-in presets + Look Intensity, Faded Film, Sharpen, Vibrance | `ColorGrade.from_preset`, `color.Perceptual` |
| 3. **RGB Curves** | Interactive `poraui.line_chart` tone curve + Black Lift, Midtones, and Highlight Gain controls | Quadratic / monotone cubic tone mapping |
| 4. **Color Wheels & Match** | 3 GPU RGB Color Wheels (Shadows / Midtones / Highlights) + Lift, Gamma, and Gain sliders | `color.LiftGammaGain` |
| 5. **HSL Secondary** | Hue Center (`0–360°`), Hue Range, Sat Min, Luma Min, **Show Key Matte** (Color/Gray isolation preview), Secondary Hue Shift & Saturation | Per-pixel HSL qualifier & matte isolation |
| 6. **Vignette** | Amount, Midpoint, Roundness, Feather | Elliptical radial falloff |

In addition to the 6 interactive sections, `ColorGrade` supports `.cube` 3D LUTs (`color.CubeLut.sample(..., .Tetrahedral)`) via the engine and RPC API.

### Built-In Creative Look Presets

Eight presets are available in the **Creative Looks** section and via `color.preset`:

- `Natural` (`none`): Identity neutral grade.
- `Warm` (`cinema_warm`): Warm tungsten balance, lifted amber highlights, gentle contrast.
- `Noir` (`noir_mono`): Full desaturation with high-contrast deep blacks and crisp highlights.
- `Teal/Org` (`teal_orange`): Cool teal shadow lift paired with warm orange highlight gain.
- `Vintage` (`vintage_fade`): Raised black floor, soft contrast, muted saturation.
- `Vivid` (`vivid_pop`): Bright punchy exposure, contrast, saturation, and vibrance boost.
- `Bleach` (`bleach_bypass`): Silver-retention high-contrast desaturated film look.
- `Cinema` (`cinema_teal`): Deep cinema contrast with cool shadow tinting.

### Live GPU Scopes

`film_render.compute_scopes` and `textures.blood` render two real-time GPU scopes from the graded Program Monitor framebuffer:

- **Waveform (Luma · IRE 0–100):** Green phosphor scatter trace across Rec. 709 luma (`0.2126 R + 0.7152 G + 0.722 B`) with average and peak IRE badge (`Avg % · Pk %`).
- **Vectorscope (YUV Chroma):** Circular chrominance plot showing hue angle and saturation spread.

## Audio Mixer, Per-Track DSP Rack, and Broadcast VU Meters

Switching to the **Audio** workspace focuses the **Audio Mixer** alongside the Media Bin, Program Monitor, Timeline, and the right-docked **Broadcast Vertical Stereo VU Meter**.

<!-- mdbooklet:image width="100%" align="center" caption="Audio Mixer workspace featuring the Master Stereo Bus (its button -14 LUFS works on the peak), Per-Track DSP Rack (only the EQ volume and the compressor are heard), and docked Broadcast Vertical Stereo VU Meter." -->
![Audio Mixer workspace with Master Stereo Bus, Per-Track DSP Rack, and Vertical Stereo VU Meter](img/audio_mix_light.png)

### Master Bus and Per-Track Controls

**Not all controls are heard yet.** The window shows them, and keeps what you choose in the project. In the sound, both when you play and in the WAV, this is what they do today:

| Control | Today |
|---|---|
| Gain, Pan, Mute, Solo | work |
| Compressor and its threshold | work |
| EQ: Low, Mid, High | make the whole track louder or softer, by a quarter of their sum. They do not change the tone |
| High-Pass Filter, Reverb, Delay | no effect |
| True-Peak Limiter | the switch has no effect. The whole mix is always limited softly |
| Automation Mode | no effect |
| Constant-Power Crossfades | changes only the first and last 10 ms of each clip |
| Normalize -14 LUFS | brings the loudest peak near -14 dB. It does not measure loudness |
| `M`, `S`, `I` in the meter | all three show the same average level, and not LUFS |
| `TP` in the meter | the loudest sample |

- **Master Stereo Bus:** Live Left/Right peak meters, peak `dBFS` badge (green nominal / red near 0 dBFS), and the button **Normalize -14 LUFS**, which works on the peak.
- **Per-Track Strips (`A1`, `A2`, ...):** Mute (`M`), Solo (`S`), Automation Mode selector (`Read`, `Latch`, `Touch`, `Write`, no effect yet), Gain (`-36` to `+12 dB`), and equal-power Stereo Pan (`-1.0` to `+1.0`).
- **Per-Track DSP Effects Rack (`DSP Rack` / `Hide DSP`):** Collapsible set of controls per audio track:
  - **3-Band Parametric EQ** (Low, Mid, High `±12 dB`) (volume only, today) + **High-Pass Filter** (`0–300 Hz`, no effect yet)
  - **Compressor** (with Threshold `-36..0 dB`) + **True-Peak Limiter** (no effect yet)
  - **Reverb** and **Delay** sends (no effect yet)
  - **Constant-Power Crossfades** toggle
- **Docked Vertical Stereo VU Meter:** Always visible on the right of the timeline (`64px` wide) with a 28-segment green/amber/red L/R bar graph, yellow peak-hold markers, `0` to `-57 dB` scale, and `M` / `S` / `I` / `TP` readouts (see the table above).

### Pure-Blood Audio Engine (`film_render.mix_audio`)

1. **Mute and solo routing:** Muted tracks are skipped; when any track is soloed, only soloed tracks contribute.
2. **Source synthesis and decoding:** `AudioTone` clips synthesize harmonic stereo beds; `AudioWav` clips decode PCM/float WAV files via `audio.decode_wav`.
3. **Keyframed gain, panning, and limiting:** Evaluates `clip.audio.volume_db_at(local_tick)`, applies 10 ms anti-click edge fades, equal-power panning (`audio.equal_power_pan`), and `audio.tanh7` master soft-clip limiting.
4. **WAV export:** Encodes the stereo mix into 16-bit PCM WAV via `audio.encode_wav_i16`.
