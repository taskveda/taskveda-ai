# TaskVeda AI

**The coding agent built for students.**

TaskVeda AI is TaskVeda’s student-ready coding agent: a clean launcher + configuration layer on top of the proven, MIT-licensed [OpenCode](https://github.com/anomalyco/opencode) engine. You get a real coding agent used by developers, pre-configured for learning and building — with free models, zero setup drama, and an isolated setup that never touches your existing OpenCode install.

> **Honest by design.** TaskVeda AI is powered by the OpenCode engine (MIT). TaskVeda’s contributions are the launcher, installers, config, branding, and curriculum integration in this repo. See [NOTICE.md](NOTICE.md).

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE-TASKVEDA.md)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-blue)](#run-it-in-2-minutes)
[![Release](https://img.shields.io/github/v/release/taskveda/taskveda-ai)](https://github.com/taskveda/taskveda-ai/releases/latest)

**⬇️ Download:** [TaskVeda AI (latest release)](https://github.com/taskveda/taskveda-ai/releases/latest) · Command: `taskveda` · Built by [TaskVeda](https://www.taskveda.in)

## What you get

- **Free to start** — default model is `opencode/deepseek-v4.1-flash-free` (no API key needed).
- **10+ free models** — switch anytime with `/models` inside TaskVeda AI.
- **One-command setup** — install, open a new terminal, run `taskveda`.
- **Isolated & safe** — its own config/data/cache under `~/taskveda-ai/`; your existing OpenCode setup is never touched.
- **Works with your own keys** — add any provider key via `/connect` when you want.
- **Real sample project included** — a working Study Notes App you can open instantly.

## Run it in 2 minutes

### macOS / Linux (Terminal)

```bash
git clone https://github.com/taskveda/taskveda-ai.git
cd taskveda-ai
chmod +x install.sh launcher/taskveda
./install.sh
```

Then **open a NEW terminal window** (so your PATH updates) and run:

```bash
taskveda                                      # interactive coding agent (TUI)
taskveda run "Build me a study notes app"     # build something in one line
```

No `git`? Download **TaskVeda AI** (ZIP: `taskveda-ai-v0.1.0.zip`) from [Releases](https://github.com/taskveda/taskveda-ai/releases/latest), unzip it, open a terminal in the folder, and run `./install.sh`.

**macOS Apple Silicon (direct TaskVeda download):** the installer downloads the `taskveda-ai` binary automatically. You can also download it manually from the [latest release](https://github.com/taskveda/taskveda-ai/releases/latest), place it at `~/bin/taskveda-ai`, then run `chmod +x ~/bin/taskveda-ai`. The `taskveda` command uses this TaskVeda binary when present.

### Windows (PowerShell)

```powershell
git clone https://github.com/taskveda/taskveda-ai.git
cd taskveda-ai
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Then **open a NEW PowerShell window** and run:

```powershell
taskveda                                      # interactive coding agent (TUI)
taskveda run "Build me a study notes app"     # build something in one line
```

No `git`? Download **TaskVeda AI** (ZIP: `taskveda-ai-v0.1.0.zip`) from [Releases](https://github.com/taskveda/taskveda-ai/releases/latest), unzip it, open PowerShell in the folder, and run the install command above.

## First run

- **Default model:** `opencode/deepseek-v4.1-flash-free` — free, no API key needed to start.
- **Switch models:** type `/models` inside TaskVeda AI to pick from other free models (e.g. MiMo, Nemotron, Flint, Tidepool and more as the catalog updates).
- **Use your own key:** type `/connect` inside TaskVeda AI to add a provider key whenever you want.
- **Runs locally, isolated:** TaskVeda AI keeps its own config, sessions and cache (see below). Your default OpenCode setup is never touched, and stray API keys exported in your shell are ignored so the free default works reliably.

## Auto-updates & new free models

New free models show up automatically — no reinstall, no manual config editing:

- **Live model catalog:** the engine fetches the current model list, so `/models` inside TaskVeda AI shows the latest available free models.
- **Daily silent engine refresh (macOS/Linux):** the launcher checks for an engine update at most once a day in the background. It never blocks or breaks a launch. Opt out: `TASKVEDA_NO_AUTOUPDATE=1 taskveda`
- **Auto-heal for retired default model (macOS/Linux):** during the daily refresh, if your configured default model is no longer in the catalog, TaskVeda AI automatically switches the default to a currently available free model.
- **Update on demand:** run `taskveda update` to refresh the engine now. Then reopen TaskVeda AI and check `/models` for the latest free lineup.
- **Manual fallback (anytime):** run `taskveda update`, open `taskveda`, then type `/models` and pick a current free model.

## Try a sample right now — Study Notes App (works offline)

This sample app is included in the repo as a verified starter project.

**Option A — instant (no install, no network):** open [`examples/study-notes-app/index.html`](examples/study-notes-app/index.html) in any browser (Windows: double-click the file). Add a note, search it, open Study Mode for flashcards, toggle dark mode. Notes stay in your browser’s `localStorage` — private, nothing leaves your laptop.

**Option B — serve it like a real app:**

```bash
cd examples/study-notes-app
python3 -m http.server 8000    # Windows: py -m http.server 8000
# open http://localhost:8000
```

**Then build your own:** go back to the repo root and try

```bash
taskveda run "Build me a resume analyzer web app"
```

That’s the TaskVeda flow: one prompt, a working project, then improve it with follow-up prompts.

## Commands you’ll use most

```bash
taskveda                                   # start interactive TUI
taskveda run "Build me a portfolio site"   # one-shot build
taskveda update                            # refresh the engine
taskveda mcp list                          # list MCP servers
taskveda --version                         # check installed engine version
```

## Repo structure

```text
.
├── config/taskveda-ai/        # TaskVeda default config (model + UI)
│   ├── config.jsonc
│   └── cli.json
├── examples/
│   └── study-notes-app/       # Offline sample app (HTML/CSS/JS)
├── launcher/
│   ├── taskveda               # macOS/Linux launcher
│   └── taskveda.cmd           # Windows launcher
├── install.sh                 # macOS/Linux installer
├── install.ps1                # Windows installer
├── NOTICE.md                  # OpenCode attribution
├── LICENSE                    # OpenCode engine MIT license (upstream)
└── LICENSE-TASKVEDA.md        # TaskVeda contributions MIT license
```

## How isolation works

| Piece | Location |
|---|---|
| Config | `~/taskveda-ai/config-home/` |
| Sessions & data | `~/taskveda-ai/data-home/` |
| Cache | `~/taskveda-ai/cache-home/` |
| Engine | your existing MIT-licensed OpenCode binary, run with `--standalone` |

Set `TASKVEDA_AI_HOME` to relocate the base folder if needed.

The installer will:
1. Install the OpenCode engine if it is missing (official installer)
2. Copy the TaskVeda AI config to `~/taskveda-ai/config-home/`
3. Install the `taskveda` launcher to `~/bin` and `~/.local/bin` (macOS/Linux) or `%USERPROFILE%\.local\bin` (Windows)
4. Back up any existing TaskVeda config to `opencode.jsonc.bak` before refreshing

## Troubleshooting

| Problem | Fix |
|---|---|
| `taskveda: command not found` | Open a **new** terminal window. Until then use the full path: `~/bin/taskveda` (macOS/Linux) or `%USERPROFILE%\.local\bin\taskveda.cmd` (Windows). |
| "engine not found" on launch | Re-run the installer (`./install.sh` / `.\install.ps1`) — it installs the engine if missing — then launch again. |
| Default model is unavailable / retired | Run `taskveda update`, open `taskveda`, then type `/models` and pick a current free model. |
| Windows blocks `install.ps1` | Run: `powershell -ExecutionPolicy Bypass -File .\install.ps1` (applies to this one run only). |
| macOS blocks the prebuilt binary | Run once: `xattr -d com.apple.quarantine ~/bin/taskveda-ai` |
| Free model is slow or busy | Inside TaskVeda AI, type `/models` and switch to another free model. |
| Something looks broken | Delete `~/taskveda-ai` (macOS/Linux) or `%USERPROFILE%\taskveda-ai` (Windows), re-run the installer, and you get a clean TaskVeda AI. Your normal OpenCode setup is unaffected. |

## Uninstall

Removes TaskVeda AI only — your regular OpenCode setup stays untouched.

macOS / Linux:

```bash
rm -rf ~/taskveda-ai ~/bin/taskveda ~/.local/bin/taskveda ~/bin/taskveda-ai
```

Windows (PowerShell):

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\taskveda-ai" -ErrorAction SilentlyContinue
Remove-Item -Force "$env:USERPROFILE\.local\bin\taskveda.cmd" -ErrorAction SilentlyContinue
```

## Paid batch license (how it works)

For TaskVeda’s paid 50-student batch, access can be controlled with a per-student license key.

```text
Student runs taskveda
      |
      v
Already activated on this device?
      |
  YES +--> Open TaskVeda AI
      |
      NO
      v
Enter license key
      |
      v
Launcher sends key + device ID to TaskVeda license server
      |
      v
Server validates key
      |
  +---+---+
  |       |
 OK     NOT OK
  |       |
  v       v
Save     Block with clear error
activation  (invalid / revoked / device limit)
  |
  v
Open TaskVeda AI
```

**What this means**
- 1 license key = 1 paid student (default: 1 device).
- First run: student pastes key once.
- After activation: TaskVeda opens normally on that device.
- TaskVeda can revoke misused keys or limit devices.

See `admin/PRIVATE-BATCH-LICENSING.md` and `admin/AUTOMATION-SETUP.md` for the owner-side setup.

## For mentors / prompt engineering

This repo is the source of truth for the TaskVeda AI student setup. When giving prompts to students (or using this repo as context for AI-assisted prompt engineering), the key facts are:

- Launcher command: `taskveda` (interactive) / `taskveda run "..."` (one-shot)
- Default config: `config/taskveda-ai/config.jsonc`
- Free default model: `opencode/deepseek-v4.1-flash-free`
- Students can switch models with `/models` and add keys with `/connect`
- Sample project: `examples/study-notes-app/` (offline, no build step)

## Credits

- Engine: [OpenCode](https://github.com/anomalyco/opencode) by AnomalyCo — MIT License
- TaskVeda launcher, configuration, installers, docs, and sample integration: [TaskVeda](https://www.taskveda.in)

## License

MIT, in two layers:

- **OpenCode engine:** MIT License © 2025 opencode — see [LICENSE](LICENSE).
- **TaskVeda AI contributions** (launcher, installers, config, docs, sample integration): MIT License © 2026 TaskVeda — see [LICENSE-TASKVEDA.md](LICENSE-TASKVEDA.md).

---
Built by [TaskVeda](https://www.taskveda.in) · *Your Career. Our Mission.*
