# Introduction

**Blood Film is the inside of a film editor: a timeline with tracks, colour that you can measure, and a mixer for the sound.** It works in a window, and also without one, for a script or an agent. It runs on your own machine.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hfilm` is one of them.

> **It does not open or write video files yet**, such as MP4 or MOV. It works with still pictures, WAV sound, titles and test pictures. To edit the videos that you have, look at [Blood Video Director](https://bloodos.twin.tf/apps/hvideo/).

## Why we made it

Film has 24 pictures in a second. Television has 25, or 29.97. An app that rounds such numbers is a little wrong at each cut, and after an hour the lips are no longer with the voice. Blood Film counts in very small whole steps that fit all these speeds, so nothing is rounded.

The second problem: when an editor is only a window, a script or an agent cannot make a cut, or check one. Blood Film has commands for that too.

Blood Film is a port of [FilmCraft](https://github.com/storytold/filmcraft), which is open source. We thank its makers. Ours is written in Blood, the language of our apps.

## What it does

| You can | With |
|---|---|
| put clips on tracks, cut them, move them, close the gaps | [the timeline](03_timeline_and_editing.md) |
| let one picture go over into the next, and add titles and captions | [Effect Controls and Text](03_timeline_and_editing.md) |
| change the colour, and see it in two instruments | [the Color screen](04_color_and_audio.md), with 8 looks to begin with |
| make tracks louder, softer or silent, and move them left or right | [the Audio screen](04_color_and_audio.md) |
| save pictures, a row of pictures, or the sound as WAV | [Export](05_cli_and_formats.md) |
| take your cuts to another editor | [lists in EDL, FCPXML and OpenTimelineIO](05_cli_and_formats.md) |

<!-- mdbooklet:image width="100%" align="center" caption="Blood Film Edit workspace in Light Broadcast theme with Media Bin, Source Monitor, Program Monitor, Multi-Track Timeline, and Vertical Stereo VU Meter." -->
![Blood Film Edit workspace in Light Broadcast theme](img/timeline_light.png)

At the top left is what you have. In the middle you look at one clip, and at the right at the film. The timeline is at the bottom. The button with the moon makes the window dark, which is easier for the eyes when you work on colour.

<!-- mdbooklet:image width="100%" align="center" caption="Blood Film Edit workspace in Dark Broadcast theme for low-glare grading and long editing sessions." -->
![Blood Film Edit workspace in Dark Broadcast theme](img/timeline_dark.png)

## How it fits together

<!-- mdbooklet:image width="100%" align="center" caption="Pictures and sound go in. Pictures, sound and lists of the cuts come out" -->
![Who uses it, the two programs, the code that they share, and your files](svg/parts.svg)

1. There are two programs. `hfilm_ui` is the window. `hfilm` has no window: you give it commands, or it runs as a service for other apps.
2. Both contain the same code. The window does not need the service to run.
3. Your work is a list: which clip, from where to where, on which track, with which colour. Your own files are not changed.
4. For each moment the app makes the picture from that list, and adds up the sound of the tracks.
5. The list is kept in a `.bfilm` file. Your pictures and sounds are not in it, so take them along when you move to another computer.

More in [Architecture](02_architecture.md).

## What makes it different

- **Time is never rounded.** A second has 254,016,000,000 steps. All eight picture speeds from 23.976 to 60, and the usual speeds of sound, fit in it exactly. See [The time base](03_timeline_and_editing.md).
- **It also works without a window.** `hfilm` needs no screen and no graphics card. It can make a cut, draw a picture and mix the sound on a server.
- **All of it is in the app.** It needs no other program to make its pictures and its sound. That is also why it has no video files yet.
- **Your work is not locked in.** It writes lists of your cuts in three kinds that are made for other editors.

A finished film editor does far more: it opens what comes from a camera, and it writes a film. This one does neither.

## How far it is

- **It works:** cutting, titles, colour, transitions, undo up to 100 steps, mixing to WAV, and the lists. Automatic tests cover the library, the service and the window: see [Testing](06_development_and_testing.md).
- **Open work of the service stays open over a stop:** it is written some seconds after each change. Only what you could undo is gone then.
- **Missing: video files.** You cannot open one, and you cannot write one. You get single pictures, a row of pictures, or WAV.
- **Part of the sound screen has no effect.** Loudness, left and right, silent, solo and the compressor work. Reverb, delay, the high-pass filter, the switch of the limiter and the automation modes change nothing that you hear. The three sliders of the EQ only make the whole track louder or softer.
- **Normalize -14 LUFS** looks at the loudest peak. It does not measure loudness as LUFS does, and the meter does not either. Do not trust them for a broadcaster.
- **No fonts.** Titles have one simple shape, made of small blocks.
- **Not tried:** we have no record that another editor opened our lists. The tests look at what is in them, and read our own EDL back.

## Where to go

| You want to | Read |
|---|---|
| make your first cut | [Your first cut in 5 minutes](01_walkthrough.md) |
| know all about cutting, or find a key | [Timeline and editing](03_timeline_and_editing.md) |
| work on colour and sound | [Colour and audio](04_color_and_audio.md) |
| export, or write a script | [Export, commands and formats](05_cli_and_formats.md), [All commands](08_commands/01_overview.md) |
| use it from another app | [The service](07_rpc_backend.md) |
| know how it is built, or work on it | [Architecture](02_architecture.md), [Building and testing](06_development_and_testing.md) |
