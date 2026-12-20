# REA: CLI, standalone server and TUI connection lifecycle
_Generated 2026-12-20 · TaskVeda AI REA knowledge base · source-based investigation_

## Question
What happens from the moment `opencode`/`taskveda` is invoked with a prompt through to the TUI rendering and reconnecting, how does a `--standalone` private server replace the background service for that one command, and which parts of that lifecycle does TaskVeda AI wrap or change?

## Answer
1. **Shell entry.** `bin/opencode.cjs` is the npm `opencode` bin. It resolves a native binary (env `OPENCODE_BIN_PATH` → cached copy → `node_modules` platform/AVX2/musl lookup via `findBinary`) and re-spawns it with `process.argv.slice(2)` and forwarded SIGINT/SIGTERM/SIGHUP/SIGUSR1. The JS entry `src/index.ts` builds an Effect CLI from `Commands` + lazy `Handlers` and calls `Runtime.run(Commands, Handlers, ...)`.
2. **Root command + prompt.** The root `Spec` (name from `OPENCODE_CLI_NAME`, branded here as "TaskVeda AI command line interface") accepts a directory argument, `--session`, `--continue`, and `--prompt`/`-p`. The default handler (`handlers/default.ts`) is used when no subcommand matches — including `opencode -p "..."` / `taskveda "..."` with a prompt. (`opencode run <message>` is the separate non-interactive subcommand.)
3. **Flag definition.** `Standalone` is a `GlobalFlag.Setting` boolean, default false, described as "Run with a private server instead of the background service". `--server` and `--standalone` are mutually exclusive.
4. **Server resolution.** `ServerConnection.resolve` reads both the arg and global flag. If `--standalone` (or the background service is disabled, or `autostart:false` found no service) it calls `standalone.start()` and returns `{ endpoint, standalone: true }` — no managed `service` object, so no `reconnect`/`restart` callbacks are passed to the TUI. With an explicit `--server` it health-checks the remote URL instead; otherwise it ensures/discovers the background service.
5. **Private server.** `standalone.ts` spawns `selfCommand() serve --stdio --port 0` as a child, with a random 32-byte base64url password injected as `OPENCODE_PASSWORD`, `stdin: "pipe"` acting as an ownership lease (server treats EOF as end of lease, so killing the TUI kills the server), and reads the first stdout line `{ "url": ... }` as the ready endpoint; auth is HTTP basic `opencode:<password>`. Port 0 means the OS assigns it at runtime. "For this command only" is explicit: machine commands reject `--standalone` with "*--standalone starts a server for this command only; a machine needs one that keeps running.*"
6. **TUI handoff.** The default handler dynamically imports `@opencode/tui` and calls `run()` with `server.endpoint`, `local: requestedServer === undefined`, optional `service.reconnect/restart` (absent for standalone), the prompt in `args.prompt`, config/updater helpers, and `terminalHandoff`.
7. **TUI connection object.** `packages/tui/src/context/client.tsx` creates the connection with `createClientConnection(api, { reconnect: service?.reconnect, onEvent, ... })`. In `packages/client/src/solid/connection.ts` the event stream subscribes to `api.event.subscribe`, requires the first event to be `server.connected`, then sets status `connected`; on drop it records `disconnected`, sets status `reconnecting`, calls the optional `reconnect` callback (managed service `Service.ensure`) to re-resolve the API, and retries after a 1s default delay (2s connect timeout, 45s idle watchdog). Status is exported via `status: () => connection.status`.
8. **Status values.** `ClientConnectionStatus` (what `client.connection.status()` returns) = `"connected" | "connecting" | "reconnecting"`. The richer event/history type adds `"disconnected"`.
9. **Reconnect overlay.** In `app.tsx` an Effect watches `client.connection.status()`: on `connected` it hides the overlay; otherwise it arms a timer (1000ms if `reconnecting`, else 5000ms) that would call `setShowReconnecting(true)`. `<Show when={showReconnecting()}>` renders `<Reconnecting managed={client.restart !== undefined} />`, a full-screen (absolute, zIndex 10000, dimmed) modal whose spinner reads "Restarting service…" for a managed service or "Connection lost…" otherwise, with "Your session will resume automatically." / "Reconnecting to the server automatically."
10. **TaskVeda AI change.** Fork commit `5afd5934` (HEAD) commented out `setShowReconnecting(true)` (`app.tsx:1432`) and added the comment "TaskVeda AI: reconnect silently in the background…". The timer still runs but never shows the modal: transient event-stream retries are now silent. The same commit renames the Node SEA binary to `taskveda-ai(.exe)` and sets `OPENCODE_CLI_NAME` to `taskveda`.
11. **TaskVeda AI wrapper.** `launcher/taskveda` (POSIX) exports isolated XDG dirs under `$HOME/taskveda-ai`, clears provider keys, prefers the branded `$HOME/bin/taskveda-ai` Node SEA binary, then `$HOME/.opencode/bin/opencode`, then `PATH`; it runs the server-checked license gate before launch (24h local recheck, offline-tolerant) and finally `exec "$OPENCODE_BIN" --standalone "$@"`. `taskveda.cmd` mirrors this on Windows with `activate-license.ps1` and `--standalone %*`. Version is 0.1.6 in both.

## Evidence

| Claim | Source path | File:line | What it shows |
|---|---|---|---|
| `opencode` bin is a CJS shim that resolves a native binary and spawns it with argv + signal forwarding | `taskveda-fork/packages/cli/bin/opencode.cjs` | 11-12, 33, 111, 126, 135 | `childProcess.spawn(target, process.argv.slice(2))`; `OPENCODE_BIN_PATH`; `findBinary`; `run(resolved)` |
| JS entry builds Effect CLI and runs it | `taskveda-fork/packages/cli/src/index.ts` | 54, 147 | `Runtime.handlers(Commands, {...})`; `Runtime.run(Commands, Handlers, { version })` |
| Root command is branded and takes `--prompt` | `taskveda-fork/packages/cli/src/commands/commands.ts` | 72-73, 91 | `Spec.make(typeof OPENCODE_CLI_NAME ... "opencode", { description: "TaskVeda AI command line interface", ... })`; `prompt` flag with alias `-p` |
| `--standalone` defined as global boolean | `taskveda-fork/packages/cli/src/commands/commands.ts` | 15-20 | `GlobalFlag.Setting("standalone")`, `Flag.Boolean`, default false, description "Run with a private server instead of the background service" |
| `--server` + `--standalone` rejected | `taskveda-fork/packages/cli/src/services/server-connection.ts` | 31-33 | `standalone` resolved from arg/flag; error "--server and --standalone cannot be combined" |
| Standalone path starts private server (or service disabled) | `taskveda-fork/packages/cli/src/services/server-connection.ts` | 51-52 | `if (standalone \|\| ...disabled === true) return { endpoint: yield* start(), standalone: true }` |
| Private child server command, port 0, password env, stdin lease | `taskveda-fork/packages/cli/src/services/standalone.ts` | 18, 20, 24, 28, 37, 52-53 | `serve --stdio --port 0`; `OPENCODE_PASSWORD: password`; `stdin: "pipe"`; random password; `{url}` + basic auth |
| Default handler passes `standalone` into resolution, then launches TUI | `taskveda-fork/packages/cli/src/commands/handlers/default.ts` | 48-50, 109-110, 120, 123 | `ServerConnection.resolve({ standalone: input.standalone })`; dynamic `import("@opencode/tui")`; `local: requestedServer === undefined`; `service.reconnect` |
| "For this command only" semantics | `taskveda-fork/packages/cli/src/commands/handlers/machine/common.ts` | 25-28 | Machine commands fail with "--standalone starts a server for this command only…" |
| `opencode run` never leaves a new service running | `taskveda-fork/packages/cli/src/commands/handlers/run.ts` | 10 | `ServerConnection.resolve({ autostart: false })` |
| standalone threaded into one-shot run | `taskveda-fork/packages/cli/src/run/run.ts` / `noninteractive.ts` | run.ts:141, noninteractive.ts:120, 229 | `standalone: input.server.standalone`; global-form ownership checks |
| TUI builds connection with managed reconnect callback | `taskveda-fork/packages/tui/src/context/client.tsx` | 38-54 | `createClientConnection(api, { reconnect: service?.reconnect ... })`; returns `connection` and `restart: service?.restart` |
| Status values returned by `status()` and event type | `taskveda-fork/packages/client/src/solid/connection.ts` | 5, 10, 253 | `ClientConnectionStatus = "connected" \| "connecting" \| "reconnecting"`; event status adds `"disconnected"`; `status: () => connection.status` |
| Event stream handshake + reconnect behaviour | `taskveda-fork/packages/client/src/solid/connection.ts` | 33-34, 108, 165 | 2s connect timeout, 1s reconnect delay; first event must be `server.connected`; on drop `setConnection({ status: "reconnecting", ... })` |
| Overlay timer logic | `taskveda-fork/packages/tui/src/app.tsx` | 1414-1415, 1422-1434 | `showReconnecting` signal; hide on `connected`; 1000ms when `reconnecting` else 5000ms; `// setShowReconnecting(true)` |
| Overlay render + managed flag | `taskveda-fork/packages/tui/src/app.tsx` | 1515-1516 | `<Show when={showReconnecting()}><Reconnecting managed={client.restart !== undefined} /></Show>` |
| Overlay is full-screen and shows "Connection lost…" | `taskveda-fork/packages/tui/src/component/reconnecting.tsx` | 10-11, 31, 35 | absolute/zIndex 10000; `props.managed ? "Restarting service…" : "Connection lost…"` |
| Fork silenced the overlay | `taskveda-fork` commit `5afd5934` (`git show`) / `app.tsx` | 1428-1432 | `setShowReconnecting(true)` → `// setShowReconnecting(true)` plus TaskVeda comment |
| Node SEA binary renamed to TaskVeda brand | `taskveda-fork/packages/cli/script/build-node.ts` / `vite.node.config.ts` | build-node.ts:115, 122; vite:282 | `Node SEA builder is unavailable`; binary `taskveda-ai(.exe)`; `OPENCODE_CLI_NAME: "taskveda"` |
| Launcher version, isolation, binary preference, license gate, `--standalone` | `taskveda-ai-src/launcher/taskveda` | 5, 8-10, 12, 14-20, 69-87, 162, 379 | `TASKVEDA_AI_VERSION="0.1.6"`; XDG dirs; `unset OPENAI_API_KEY ANTHROPIC_API_KEY`; branded-first preference; license gate; final `exec "$OPENCODE_BIN" --standalone "$@"` |
| Windows launcher mirrors wrapper | `taskveda-ai-src/launcher/taskveda.cmd` | 5, 7-9, 14-17, 29-32, 40, 44, 48 | version 0.1.6; `taskveda-ai.exe` first; activate-license.ps1 gate; `--standalone %*` with fallbacks |

## How TaskVeda AI implements it
- **Branding/engine:** the fork's Node SEA build emits `taskveda-ai(.exe)` and compiles the CLI under the name `taskveda`, so the root `Spec` self-describes as "TaskVeda AI command line interface".
- **Binary preference:** `launcher/taskveda` prefers the branded Node SEA binary at `$HOME/bin/taskveda-ai`, then the stable `@opencode/cli` engine at `~/.opencode/bin/opencode`, then `PATH`. Windows prefers `%TASKVEDA_AI_HOME%\bin\taskveda-ai.exe` / `%USERPROFILE%\.opencode\bin\taskveda-ai.exe`.
- **Isolation:** all XDG config/data/cache are redirected into `$TASKVEDA_AI_HOME` (default `$HOME/taskveda-ai`), and stray exported OpenAI/Anthropic keys are unset so the free model path isn't broken.
- **License gate ordering:** version/help handling comes first; then the license gate (local `license.meta` with status/expiry, revocation recheck at most once per 24h over a Google Apps Script endpoint; offline/local record tolerated, explicit `0` = blocked) runs **before** the engine is exec'd. `license`/`activate`, `update`, and `mcp` are special-cased; `mcp` is exec'd **without** `--standalone`, while the normal path always appends `--standalone`.
- **Lifecycle effect:** because every normal launch is `--standalone`, TaskVeda AI always gets a per-command private `serve --stdio --port 0` child whose lifetime is tied to the TUI's stdin lease, instead of adopting/starting a shared background service. The TUI therefore has no managed `service.reconnect` callback.
- **Overlay change:** fork commit `5afd5934` comments out `setShowReconnecting(true)`, so the full-screen "Connection lost…" overlay is never raised; reconnection happens silently in the background (managed variant would read "Restarting service…").

## Limitations / unknowns
- **Runtime-only facts:** the actual URL/port, password, whether the private server stays healthy, and whether a dropped standalone stream ever reconnects cannot be proven from source. `standalone.ts` asks the OS for port 0 and learns the URL from the child's first stdout line; no runtime capture was performed (read-only investigation).
- **Standalone reconnect:** `client.tsx` passes no `reconnect` callback when `service` is absent; source shows the retry loop still runs, but whether it can recover a dead standalone server is not determinable statically.
- **License backend:** the Apps Script endpoint URL, key validity, roles, revocation and name flow are external; source only shows the client-side gate. No keys, hashes or endpoint value are reproduced here.
- **Installed binaries:** whether the branded `taskveda-ai` actually exists on a given machine is an install-time fact, not provable from these sources.
- **Scope:** only the two named directories were read; no OpenCode source, launcher or config was modified, and no commands were executed against a running server.

## Verification
Commands run (read-only), with representative output:
```
git -C ~/taskveda-fork log --oneline -5
  5afd5934 Silence transient reconnect overlay in TaskVeda AI TUI
git -C ~/taskveda-fork show 5afd5934 -- packages/tui/src/app.tsx
  -        setShowReconnecting(true)
  +        // setShowReconnecting(true)
grep -n '"opencode":' packages/cli/package.json             -> 8: "./bin/opencode.cjs"
grep -n 'standalone' packages/cli/src/commands/commands.ts   -> 15-20, 34
grep -n 'standalone\|selfCommand\|--port\|OPENCODE_PASSWORD\|stdin' \
  packages/cli/src/services/standalone.ts                     -> 18,20,24,28,37,53
grep -n 'standalone' packages/cli/src/services/server-connection.ts -> 31,33,51,52
grep -n 'showReconnecting\|Reconnecting\|status ===' packages/tui/src/app.tsx -> 1415,1423,1432,1434,1515,1516
grep -n 'ClientConnectionStatus\|readonly status: \|status: () =>' \
  packages/client/src/solid/connection.ts                     -> 5,10,253
grep -n 'taskveda-ai\|TASKVEDA_AI_VERSION\|--standalone\|activate-license' \
  ~/taskveda-ai-src/launcher/taskveda ~/taskveda-ai-src/launcher/taskveda.cmd
  -> taskveda:5 0.1.6 · :14-20 binary preference · :379 --standalone
  -> taskveda.cmd:5 0.1.6 · :14-17 binary · :29 gate · :40 --standalone
grep -n 'taskveda-ai\|OPENCODE_CLI_NAME' packages/cli/script/build-node.ts \
  packages/cli/vite.node.config.ts                           -> 122 / 282
```
