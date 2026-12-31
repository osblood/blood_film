# Color Grading and Audio Mixing

Blood Film renders video frames and mixes multi-track audio deterministically in pure Blood using Blood's first-party `color`, `image`, `ffv1`, and `audio` packages.

## Linear-Light Color Grading Pipeline

Every video clip carries a `ColorGrade` struct evaluated by `film_render.apply_grade`. Pixels are decoded from sRGB into linear light (`color.Rgb.from_srgb_u8`), processed through each active stage in order, and encoded back to sRGB (`to_srgb_u8`):

| Stage | Control / Parameter | Backing Primitive (`color`) | Neutral Value |
|---|---|---|---|
| 1. Exposure | `exposure` (`-4.0..+4.0` stops) | `color.exposure(rgb, stops)` | `0.0` |
| 2. White Balance | `temperature` (`2000..12000 K`), `tint` (`-1..+1`) | `color.white_balance(k, tint).apply` | `6500 K`, `0.0` |
| 3. Contrast | `contrast` (`0.2..2.0` around 0.18 pivot) | Linear pivot scaling | `1.0` |
| 4. Color Wheels | `lift_rgb`, `gamma_rgb`, `gain_rgb` | `color.LiftGammaGain.apply` | `0.0 / 1.0 / 1.0` |
| 5. Perceptual | `saturation` (`0..2.5`), `vibrance` (`-1..+1`) | `color.Perceptual.apply` | `1.0 / 0.0` |
| 6. Tone Curve | `curve: Vec<CurveKnot>` | `color.Curve` (monotone cubic) | Empty |
| 7. 3D LUT | `lut_cube` (`.cube` text), `lut_intensity` | `color.CubeLut.sample(..., .Tetrahedral)` | Empty |

### Built-In Creative Look Presets

Six code-defined presets are available in both the Color workspace and the CLI (`color.preset`):

- `Natural` (`none`): Identity neutral grade.
- `CinemaWarm` (`cinema_warm`): Warm 5600 K tungsten balance, lifted amber highlights, gentle contrast.
- `NoirMono` (`noir_mono`): Full desaturation (`saturation = 0.0`) with high-contrast deep blacks and crisp highlights.
- `TealOrange` (`teal_orange`): Cool teal shadow lift paired with warm orange highlight gain.
- `VintageFade` (`vintage_fade`): Raised black floor, soft contrast (`0.88`), muted saturation (`0.78`).
- `VividPop` (`vivid_pop`): Bright punchy exposure, contrast, saturation, and vibrance boost.

### Live Video Scopes

In the **Color** workspace, `film_render.compute_scopes` analyzes the graded Program Monitor frame into a 64-column luma waveform (`min`, `mean`, and `max` luma per column using Rec. 709 weights `0.2126 R + 0.7152 G + 0.0722 B`) and displays the waveform over 0 / 50 / 100 IRE graticules alongside average and peak IRE percentages.

## Video Generators, Titles, and Transitions

`film_render` supports six visual `MediaKind` sources:

- `ColorBars`: Standard 75% SMPTE color bars with bottom PLUGE calibration strip.
- `Gradient`: Time-animated two-color horizon gradient with moving glow.
- `Solid`: Uniform RGBA matte.
- `Checker`: Alpha transparency checkerboard.
- `Title`: Transparent lower-third graphic overlay with backing bar, accent stripe, and procedural 5x7 bitmap typography.
- `ImageFile`: Decodes PNG, JPEG, BMP, GIF, or WebP files via `image.decode` and renders an explicit "MEDIA OFFLINE" slate if a file is missing.

Clips composite bottom-to-top across visible video tracks with keyframed `scale`, `pos_x`, `pos_y`, and `opacity`, plus incoming/outgoing transitions (`CrossDissolve`, `DipToBlack`, `DipToWhite`, directional wipes, and fades).

## Multi-Track Audio Mixer

`film_render.mix_audio` renders all active audio tracks into a stereo 32-bit float `audio.Buffer` at the sequence sample rate (default 48 kHz):

1. **Mute and solo routing:** Muted tracks are skipped; when any track is soloed, only soloed tracks contribute to the mix.
2. **Source synthesis and decoding:** `AudioTone` clips synthesize harmonic stereo beds; `AudioWav` clips decode PCM/float WAV files via `audio.decode_wav`.
3. **Keyframed gain and panning:** Each sample evaluates `clip.audio.volume_db_at(local_tick)`, multiplies by track gain (`audio.db_to_lin`), applies 10 ms anti-click edge fades, and pans with `audio.equal_power_pan`.
4. **Master limiter and metering:** The summed bus passes through `audio.tanh7` soft clipping to prevent harsh digital wraparound, and `measure_audio` reports stereo peak, RMS, and peak dBFS for the **Audio** workspace meters.
5. **WAV export:** `encode_wav` encodes the stereo buffer into a standard 16-bit PCM WAV file via `audio.encode_wav_i16`.
