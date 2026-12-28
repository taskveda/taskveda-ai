<p align="center">
  <img alt="TaskVeda AI" src="./docs/github-light.png" width="900">
</p>

# TaskVeda AI

<p align="center"><strong>The coding agent built for students by TaskVeda.</strong></p>

<p align="center">
  <a href="#run-it-in-2-minutes"><img alt="Platform" src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-1F6FEB?labelColor=0A1F2C"></a>
  <a href="https://github.com/taskveda/taskveda-ai/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/taskveda/taskveda-ai?color=FF6B2C&labelColor=0A1F2C"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-1F6FEB?labelColor=0A1F2C"></a>
  <a href="https://github.com/taskveda/taskveda-ai/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/taskveda/taskveda-ai?style=flat&color=FF6B2C&labelColor=0A1F2C&logo=github"></a>
</p>

<p align="center">
TaskVeda AI is TaskVeda’s student-ready coding agent for building real projects with AI.<br/>
Pre-configured for learning, free models, one-command setup, and a clean isolated setup that works on your laptop.
</p>

<p align="center">
  <a href="https://github.com/taskveda/taskveda-ai/releases/latest"><strong>⬇️ Download latest release</strong></a> ·
  Command: <code>taskveda</code> ·
  Built by <a href="https://www.taskveda.in">TaskVeda</a>
</p>

Built for the TaskVeda 45-day AI accelerator — so students can go from idea to working project fast.

<p align="center">
  <img src="./docs/taskveda-intro.gif" alt="TaskVeda AI demo" width="900">
</p>

## What you get

- **TaskVeda license access** — activate once with your TaskVeda AI key, then use TaskVeda AI on your device.
- **Free models to start** — default model is `openrouter/deepseek-v4.1-flash-free` (switch anytime with `/models`).
- **10+ free models** — switch anytime with `/models` inside TaskVeda AI.
- **One-command setup** — install, open a new terminal, run `taskveda`.
- **Isolated & safe** — its own config/data/cache under `~/taskveda-ai/`; your other setups are never touched.
- **Works with your own keys** — add any provider key via `/connect` when you want (your key = your own limit).
- **Real sample project included** — a working Study Notes App you can open instantly.

## Run it in 2 minutes

### macOS / Linux (Terminal)

```bash
curl -fsSLO https://www.taskveda.in/downloads/taskveda-ai.zip
unzip -oq taskveda-ai.zip -d taskveda-ai && cd taskveda-ai
chmod +x install.sh launcher/taskveda
./install.sh
```

During install you’ll be asked for your **TaskVeda AI license key** (required for everyone). Activation must complete before setup finishes.

Then **open a NEW terminal window** (so your PATH updates) and run:

```bash
taskveda                                      # start TaskVeda AI (already activated during install)
taskveda run "Build me a study notes app"     # build something in one line
```

No `git`? Download **TaskVeda AI** (ZIP: `taskveda-ai-v0.1.0.zip`) from [Releases](https://github.com/taskveda/taskveda-ai/releases/latest), unzip it, open a terminal in the folder, and run `./install.sh`.

**macOS Apple Silicon (direct TaskVeda download):** the installer downloads the `taskveda-ai` binary automatically. You can also download it manually from the [latest release](https://github.com/taskveda/taskveda-ai/releases/latest), place it at `~/bin/taskveda-ai`, then run `chmod +x ~/bin/taskveda-ai`. The `taskveda` command uses this TaskVeda binary when present.

### Windows (PowerShell — not Command Prompt)

> Open **Windows PowerShell** (Start → type `PowerShell`). Do **not** paste this into Command Prompt (CMD) — CMD does not recognize `irm` and will show “not recognized as an internal or external command”.

```powershell
irm https://www.taskveda.in/downloads/taskveda-ai.zip -OutFile $env:TEMP\taskveda-ai.zip
Expand-Archive $env:TEMP\taskveda-ai.zip -DestinationPath $env:TEMP\taskveda-ai -Force
powershell -ExecutionPolicy Bypass -File $env:TEMP\taskveda-ai\install.ps1
```

If you are in Command Prompt (CMD), run this instead:

```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://www.taskveda.in/downloads/taskveda-ai.zip -OutFile $env:TEMP\taskveda-ai.zip; Expand-Archive $env:TEMP\taskveda-ai.zip -DestinationPath $env:TEMP\taskveda-ai -Force; & $env:TEMP\taskveda-ai\install.ps1"
```

During install you’ll be asked for your **TaskVeda AI license key** (required for everyone). Activation must complete before setup finishes.

Then **open a NEW PowerShell window** and run:

```powershell
taskveda                                      # start TaskVeda AI (already activated during install)
taskveda run "Build me a study notes app"     # build something in one line
```

No `git`? Download **TaskVeda AI** (ZIP: `taskveda-ai-v0.1.0.zip`) from [Releases](https://github.com/taskveda/taskveda-ai/releases/latest), unzip it, open PowerShell in the folder, and run the install command above.

## First run

- **Activate:** the installer asks for your TaskVeda AI license key and activates your device (required for everyone). If you ever need to re-activate or change keys, run `taskveda` and enter your key when asked (mentor/paid keys will also ask for your name).
- **Default model:** `openrouter/deepseek-v4.1-flash-free` (switch anytime with `/models`).
- **Switch models:** type `/models` inside TaskVeda AI to pick from other free models.
- **Use your own key:** type `/connect` inside TaskVeda AI to add a provider key (your key = your own limit).
- **Runs locally, isolated:** TaskVeda AI keeps its own config, sessions and cache under `~/taskveda-ai/`. Your other setups are never touched.

## Auto-updates & new free models

New free models show up automatically — no reinstall, no manual config editing:

- **Live model catalog:** the engine fetches the current model list, so `/models` inside TaskVeda AI shows the latest available free models.
- **Daily silent refresh (macOS/Linux):** TaskVeda AI checks for updates at most once a day in the background. It never blocks or breaks a launch. Opt out: `TASKVEDA_NO_AUTOUPDATE=1 taskveda`
- **Auto-heal for retired default model (macOS/Linux):** during the daily refresh, if your configured default model is no longer in the catalog, TaskVeda AI automatically switches the default to a currently available free model.
- **Update on demand:** run `taskveda update` to refresh TaskVeda AI now. Then reopen it and check `/models` for the latest free lineup.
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
taskveda license                           # activate or change license key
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
├── admin/                     # License automation (owner)
├── docs/                      # Social preview
├── NOTICE.md                  # Legal notices
├── LICENSE                    # Third-party license notices
└── LICENSE-TASKVEDA.md        # TaskVeda license
```

## How isolation works

| Piece | Location |
|---|---|
| Config | `~/taskveda-ai/config-home/` |
| Sessions & data | `~/taskveda-ai/data-home/` |
| Cache | `~/taskveda-ai/cache-home/` |
| Engine | TaskVeda AI engine binary, run in isolated mode |

Set `TASKVEDA_AI_HOME` to relocate the base folder if needed.

The installer will:
1. Set up the TaskVeda AI engine if it is missing
2. Copy the TaskVeda AI config to `~/taskveda-ai/config-home/`
3. Install the `taskveda` launcher to `~/bin` and `~/.local/bin` (macOS/Linux) or `%USERPROFILE%\.local\bin` (Windows)
4. Back up any existing TaskVeda config to `opencode.jsonc.bak` before refreshing

## Need help?

Mail **support@taskveda.in** or text **+91 99663 67583**.

## Troubleshooting

| Problem | Fix |
|---|---|
| `taskveda: command not found` | Open a **new** terminal window. Until then use the full path: `~/bin/taskveda` (macOS/Linux) or `%USERPROFILE%\.local\bin\taskveda.cmd` (Windows). |
| "engine not found" on launch | Re-run the installer (`./install.sh` / `.\install.ps1`) — it installs the engine if missing — then launch again. |
| Default model is unavailable / retired | Run `taskveda update`, open `taskveda`, then type `/models` and pick a current free model. |
| Windows blocks `install.ps1` | Run: `powershell -ExecutionPolicy Bypass -File .\install.ps1` (applies to this one run only). |
| macOS blocks the prebuilt binary | Run once: `xattr -d com.apple.quarantine ~/bin/taskveda-ai` |
| Free model is slow or busy | Inside TaskVeda AI, type `/models` and switch to another free model. |
| Something looks broken | Delete `~/taskveda-ai` (macOS/Linux) or `%USERPROFILE%\taskveda-ai` (Windows), re-run the installer, and you get a clean TaskVeda AI. |

## Uninstall

Removes TaskVeda AI only.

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
- Free default model: `openrouter/deepseek-v4.1-flash-free` (TaskVeda AI default)
- Students can switch models with `/models` and add keys with `/connect`
- Sample project: `examples/study-notes-app/` (offline, no build step)

## Star History

If TaskVeda AI helped you build, a ⭐ helps more students find it.

<a href="https://star-history.com/#taskveda/taskveda-ai&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=taskveda/taskveda-ai&type=Date&theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=taskveda/taskveda-ai&type=Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=taskveda/taskveda-ai&type=Date" width="600">
  </picture>
</a>

## License

- [LICENSE](LICENSE) — third-party/open-source license notices
- [LICENSE-TASKVEDA.md](LICENSE-TASKVEDA.md) — TaskVeda license for launcher/config/docs
- [NOTICE.md](NOTICE.md) — attribution and component notice

## Built by TaskVeda

TaskVeda AI is customized by [TaskVeda](https://www.taskveda.in) for students, with TaskVeda setup, defaults, licensing, and support. It runs on an open-source coding engine (see [NOTICE.md](NOTICE.md) for attribution).

---
Built by [TaskVeda](https://www.taskveda.in) · *Your Career. Our Mission.*
