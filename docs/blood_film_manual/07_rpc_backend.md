# Headless OSchema RPC Backend

Blood Film separates its headless editing backend (`hfilm`, built from `server/`) from its native GPU desktop studio (`hfilm_ui`, built from `ui/`). The headless binary links zero X11, Wayland, Vulkan, or EGL libraries and serves all editing, color grading, audio mixing, and rendering operations over Hero's binary RPC socket (`rpc_bin.sock`).

## Two-Program Split

| Binary & Package | Dependencies | Role |
|---|---|---|
| `hfilm` (`film_server`, `server/`) | `lib/film_*`, `rpcbin`, `command_line` (zero UI/GPU deps) | Headless OSchema binary RPC daemon (`--server`), Hero service lifecycle commands (`--start`, `--stop`, `--status`, `--meta`), and full headless CLI (`new`, `info`, `frame`, `render`, `edl`, `fcpxml`, `otio`, `exec`, `run`, `commands`) |
| `hfilm_ui` (`hfilm_ui`, `ui/`) | `lib/film_*`, `ui`, `poraui.*`, `ui_debug` | Native GPU PoraUI desktop studio window with `--scene`/`--snap` capture and `--debug` live automation |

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

`hero_router` automatically discovers the embedded OSchema metadata via `META` and exposes every domain at `/local/blood_film/api/<domain>/rpc` (`project`, `timeline`, `render`, `system`). Every protected method verifies caller session identity through `rpcbin.Caller.who()` while `system.ping` stays `@auth(public)`. The live service contract packed from `services/blood_film/oschemas/` is rendered directly from source in the following four domain chapters.

!!oschemas path:../../services/blood_film/oschemas order:project,timeline,render,system name:'OSchema Contract'
