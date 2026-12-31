# Command Engine & CLI Overview

Every editing, grading, transport, and delivery mutation in Blood Film flows through a single pure-Blood command dispatcher (`film_engine.Session.execute`). Because the engine has zero GUI dependencies, the exact same 37 registered commands work identically across four execution surfaces:

1. **Interactive Command Palette (`⌘K`)** inside the native GPU studio (`hfilm_ui`).
2. **Headless CLI (`hfilm exec` / `hfilm run`)** for shell scripts and CI pipelines.
3. **Single RPC Calls (`timeline.command_exec`)** over `rpc_bin.sock` or `hero_router`.
4. **Atomic Batch RPC Calls (`timeline.command_batch`)** designed for AI agents and automated rough-cut pipelines.

## Execution Surfaces

| Surface | Entry Point | Input Format | Use Case |
|---|---|---|---|
| **Command Palette** | Press `⌘K` in `hfilm_ui` | Fuzzy search by command name or action | Fast keyboard-driven editing, workspace switching, and quick exports |
| **CLI Single Command** | `hfilm exec [--project PATH \| --demo] <cmd_id> [json_params] [--save-as out.bfilm]` | Command ID + JSON object string | One-off scripted edits, inspection, or frame rendering |
| **CLI JSONL Script** | `hfilm run [--project PATH \| --demo] <script.jsonl> [--save-as out.bfilm]` | Newline-delimited `{"id":"...","params":"{...}"}` | Multi-step batch pipelines; stops on first error and reports line numbers |
| **RPC Single Call** | `timeline.command_exec(CommandRun)` | `{ project_id, command, params_json }` | Remote service automation over OSchema binary RPC |
| **RPC Atomic Batch** | `timeline.command_batch(CommandBatch)` | `{ project_id, steps: [CommandStep] }` | AI-agent workflows executing an ordered sequence of edits in one round-trip |

## Discovering Commands at Runtime

Query the live command registry from either the CLI or OSchema RPC at any time:

```bash
# Human-readable list of all 37 commands
hfilm commands

# Filter by prefix or keyword
hfilm commands color

# Machine-readable JSON schema for agents and tooling
hfilm commands --json
```

Over OSchema RPC, call `timeline.command_list()` (read-only, `@auth("film.timeline")`) to receive `[CommandInfo]` with `id`, `category`, `summary`, and `params` for every registered command.

## Timecode and Parameter Conventions

All commands accept a JSON object string (defaulting to `"{}"` when omitted). Parameters marked optional (`?`) fall back to sensible defaults such as the current playhead tick, default sequence resolution, or media duration.

### Time Arguments (`at`, `start`, `duration`)

Time arguments are parsed by `film_time.parse_time_arg` against the active sequence frame rate and accept three formats:

| Format | Example | Meaning |
|---|---|---|
| **SMPTE Timecode** | `"00:00:04:12"` or `"00:01:00;02"` | `HH:MM:SS:FF` (non-drop) or `HH:MM:SS;FF` (drop-frame) |
| **Frame Count** | `"48f"` | Exact frame offset at the active sequence frame rate |
| **Seconds** | `"2.5"` or `"2.5s"` | Floating-point seconds converted to exact integer ticks |

### Undo Snapshots and Validation

Every mutating command calls `Session.begin_edit(label)` before applying its change, pushing an immutable `Project` snapshot onto the bounded 100-entry undo stack. Track locks, non-overlapping clip invariants, and media ID references are validated automatically; if a command fails, it returns an `EngineError` with a descriptive `detail` message.

## AI-Agent Usage (`command_exec` and `command_batch`)

For AI agents building or modifying edits over `hero_router` (`/local/blood_film/api/timeline/rpc`), `timeline.command_exec` runs one command and returns `{ "command": "...", "output": "<json>" }`, while `timeline.command_batch` executes a list of `CommandStep` items in order on the target `project_id`:

```json
{
  "project_id": "proj_demo",
  "steps": [
    { "command": "media.add", "params_json": "{\"name\":\"Intro Bars\",\"kind\":\"bars\",\"seconds\":3.0}" },
    { "command": "clip.add", "params_json": "{\"track\":\"V1\",\"media_id\":6,\"start\":\"00:00:00:00\"}" },
    { "command": "color.preset", "params_json": "{\"clip_id\":7,\"preset\":\"cinema_warm\"}" },
    { "command": "marker.add", "params_json": "{\"name\":\"Act 1\",\"at\":\"00:00:01:00\",\"color\":\"amber\"}" }
  ]
}
```

Each step in `command_batch` returns its own `CommandResult` entry so callers can inspect created IDs (`media_id`, `clip_id`, `marker_id`), rendered byte counts, or updated timecodes in a single RPC round-trip.

## Command Reference Index

- **[Project, Media & Timeline Commands](02_project_media_and_timeline.md):** 27 commands covering `project.*`, `media.*`, `track.*`, `clip.*`, `transition.*`, `keyframe.*`, `transport.*`, `edit.*`, `marker.*`, `markers.*`, and `captions.*`.
- **[Color, Audio & Export Commands](03_color_audio_and_export.md):** 10 commands covering `color.*`, `clip.effects`, and `export.*`, plus the complete `hfilm` headless CLI subcommand reference.
