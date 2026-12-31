# Headless OSchema RPC Backend

Blood Film separates its headless editing backend (`hfilm`, built from `server/`) from its native GPU desktop studio (`hfilm_ui`, built from `ui/`). The headless binary links zero X11, Wayland, Vulkan, or EGL libraries and serves all editing, color grading, audio mixing, and rendering operations over Hero's binary RPC socket (`rpc_bin.sock`).

## Two-Program Split

| Binary | Package / Folder | Dependencies | Role |
|---|---|---|---|
| `hfilm` | `film_server` (`server/`) | `lib/film_*`, `rpcbin`, `command_line` (zero UI/GPU deps) | Headless OSchema binary RPC daemon (`--server`), Hero service lifecycle commands (`--start`, `--stop`, `--status`, `--meta`), and full headless CLI (`new`, `info`, `frame`, `render`, `edl`, `fcpxml`, `otio`, `exec`, `run`, `commands`) |
| `hfilm_ui` | `hfilm_ui` (`ui/`) | `lib/film_*`, `ui`, `poraui.*`, `ui_debug` | Native GPU PoraUI desktop studio window with `--scene`/`--snap` capture and `--debug` live automation |

## OSchema Contract (`services/blood_film/`)

The service contract lives in `services/blood_film/` (`service.otoml`, `oschemas/intent.otoml`, and four domain subdirectories) and is packed directly into the `hfilm` binary via `oschema meta` (`--meta`):

| Domain | Path | Methods | Responsibility |
|---|---|---|---|
| `project` | `oschemas/project/` | `project_create`, `project_open`, `project_list`, `project_info`, `project_save`, `project_close`, `project_undo` | Multi-project in-memory workspace lifecycle, `.bfilm`/`.json` persistence, and snapshot undo/redo |
| `timeline` | `oschemas/timeline/` | `media_add`, `media_list`, `track_add`, `track_set`, `track_list`, `clip_add`, `clip_list`, `clip_split`, `clip_trim`, `clip_move`, `clip_remove`, `transition_set`, `color_grade`, `color_preset`, `keyframe_set`, `marker_add`, `transport_seek`, `command_exec`, `command_list` | Multi-track editing algebra, transitions, linear-light color grading, keyframes, markers, playhead seek, and raw engine command execution |
| `render` | `oschemas/render/` | `render_frame`, `render_audio`, `render_sequence`, `export_interchange`, `scopes_measure` | Frame rendering (PNG/JPEG/BMP/FFV1), stereo 16-bit WAV audio mixdown, PNG image sequences, CMX 3600 EDL / FCPXML 1.10 / OTIO JSON export, and 64-column luma scope metrics |
| `system` | `oschemas/system/` | `ping`, `health` | Public liveness check (`ping`) and runtime health summary (`version`, `uptime_s`, `open_projects`, `total_clips`, `commands_run`) |

## Running Headless

### Direct Foreground Server

```bash
# Production service socket: ~/hero/var/sockets/local/blood_film/rpc_bin.sock
hfilm --server

# Isolated test socket: ~/hero/var/sockets/local/test_blood_film/rpc_bin.sock
hfilm --server test_blood_film
```

`hfilm --server` opens `rpcbin.stop_signals()` before starting worker tasks so `SIGTERM` or `SIGINT` drains active connections cleanly and removes `rpc_bin.sock` on exit.

### Managed Service Commands

`hfilm` implements the standard Hero `command_line` contract:

```bash
hfilm --start        # register and start under hero_proc (or screen fallback)
hfilm --status       # exit 0 when running, 3 when stopped
hfilm --health       # check readiness on rpc_bin.sock
hfilm --logs -n 100  # inspect recent daemon logs
hfilm --meta         # dump embedded OSchema service metadata as JSON
hfilm --version      # print binary version and embedded git commit
hfilm --stop         # stop the managed daemon
```

### Calling Through `hero_router`

`hero_router` automatically discovers the embedded OSchema metadata via `META` and exposes every domain at `/local/blood_film/api/<domain>/rpc` (`project`, `timeline`, `render`, `system`). Every protected method verifies caller session identity through `rpcbin.Caller.who()` while `system.ping` stays `@auth(public)`.
