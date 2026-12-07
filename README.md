# TaskVeda AI

**The coding agent built for students.**

TaskVeda AI is TaskVeda's own isolated launcher and configuration layer built on top of a proven
MIT-licensed coding agent engine.
You get the same powerful engine professional developers use — pre-configured, branded,
and ready for your 45-day AI accelerator, at **zero cost** with free models.

> Honest by design: TaskVeda AI is *powered by* a proven MIT-licensed coding engine.
> The TaskVeda launcher, configuration, curriculum integration and branding are ours;
> the underlying engine is used under MIT terms. See [NOTICE.md](NOTICE.md).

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

No `git`? Download the ZIP from [Releases](https://github.com/taskveda/taskveda-ai/releases),
unzip it, open a terminal in the folder, and run `./install.sh`.

**Prebuilt TaskVeda binary (macOS Apple Silicon):** download the `taskveda-ai` asset from the
[latest release](https://github.com/taskveda/taskveda-ai/releases/latest), place it at `~/bin/taskveda-ai`
and `chmod +x ~/bin/taskveda-ai`. The launcher prefers this rebranded binary (TaskVeda home-screen
logo and UI) whenever it is present, and otherwise falls back to the stock engine.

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

No `git`? Download the ZIP from [Releases](https://github.com/taskveda/taskveda-ai/releases),
unzip it, open PowerShell in the folder, and run the install command above.

## First run

- **Default model:** our free model (`tinsel-alpha-free`) — **free ($0)**, no API key needed to start.
- **More free models:** type `/models` inside TaskVeda AI — 10+ free models are available
  (DeepSeek V4 Flash Free, MiMo, Nemotron Free, …). Switch anytime, no restart games.
- **Your own key, your choice:** type `/connect` inside TaskVeda AI to add your own API key whenever you want.
- **Runs locally, isolated:** TaskVeda AI keeps its own config, sessions and cache (see below).
  Your default engine setup is **never touched**, and stray API keys exported in your default
  shell are ignored — so the free model just works.

## Auto-updates & new free models

New free LLMs show up automatically — no reinstall, no manual config editing:

- **Live model catalog:** the engine fetches the current model list, so typing `/models`
  inside TaskVeda AI always shows the newest free models. Switch in seconds.
- **Daily silent engine refresh (macOS/Linux):** the launcher checks for an engine update
  at most once a day in the background. It never blocks or breaks a launch.
  Opt out anytime: `TASKVEDA_NO_AUTOUPDATE=1 taskveda`
- **Update on demand (everywhere):** run `taskveda update` to refresh the engine right now.
  Afterwards, reopen TaskVeda AI and check `/models` for the latest free lineup.
- The default free model is pinned in the config (`tinsel-alpha-free`). If a free model
  ever retires, `taskveda update` + `/models` gets you onto a current free model in under a minute.

## Try a sample right now — Study Notes App (works offline)

This sample app was built by TaskVeda AI with one line:
`taskveda run "Build me a study notes app"` — and verified end-to-end
(JS syntax check + headless-browser render) before being added to this repo.

**Option A — instant (no install, no network):** open
[`examples/study-notes-app/index.html`](examples/study-notes-app/index.html)
in any browser (Windows: double-click the file). Add a note, search it,
open Study Mode for flashcards, toggle dark mode. Your notes live in your
browser's `localStorage` — private, nothing leaves your laptop.

**Option B — serve it like a real app:**

```bash
cd examples/study-notes-app
python3 -m http.server 8000    # Windows: py -m http.server 8000
# open http://localhost:8000
```

**Then build your own:** go back to the repo root and try
`taskveda run "Build me a ...(your idea)"` — a resume analyser, a portfolio
site, a quiz app. That is exactly how students use TaskVeda AI in the
45-day accelerator: one prompt, a working app, then mentors review it live.

## Troubleshooting

| Problem | Fix |
|---|---|
| `taskveda: command not found` | Open a **new** terminal window (the installer added `~/bin` / `%USERPROFILE%\.local\bin` to your PATH). Until then use the full path: `~/bin/taskveda` (macOS/Linux) or `%USERPROFILE%\.local\bin\taskveda.cmd` (Windows). |
| "engine not found" on launch | Re-run the installer (`./install.sh` / `.\install.ps1`) — it installs the engine if missing — then launch again. |
| Windows blocks `install.ps1` | Use the command above: `powershell -ExecutionPolicy Bypass -File .\install.ps1` (applies to this one run only). |
| macOS says the prebuilt binary is blocked/damaged | It is macOS Gatekeeper on a downloaded binary. Run once: `xattr -d com.apple.quarantine ~/bin/taskveda-ai` |
| Free model is slow or busy | Inside TaskVeda AI, type `/models` and switch to another free model. |
| Something looks broken | Your data is isolated — delete `~/taskveda-ai` (macOS/Linux) or `%USERPROFILE%\taskveda-ai` (Windows), re-run the installer, and you get a clean TaskVeda AI. Your normal engine setup is unaffected. |

## Uninstall

Removes TaskVeda AI only — your regular engine setup stays untouched.

macOS / Linux:

```bash
rm -rf ~/taskveda-ai ~/bin/taskveda ~/.local/bin/taskveda
```

Windows (PowerShell):

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\taskveda-ai"
Remove-Item -Force "$env:USERPROFILE\.local\bin\taskveda.cmd"
```

## How the isolation works

| Piece | Location |
|---|---|
| Config | `~/taskveda-ai/config-home/` |
| Sessions & data | `~/taskveda-ai/data-home/` |
| Cache | `~/taskveda-ai/cache-home/` |
| Engine | your existing MIT-licensed engine binary, run with `--standalone` |

Your default engine setup is **never touched** — TaskVeda AI keeps its own config,
database and cache folders, and ignores stray API keys exported in your default shell.
(Sets `TASKVEDA_AI_HOME` to relocate the base folder if needed.)

The installer will:
1. Install the engine if it is missing (official installer)
2. Copy the TaskVeda AI config to `~/taskveda-ai/config-home/`
3. Install the `taskveda` launcher to `~/bin` and `~/.local/bin`, and add them to your PATH

## Credits

- Engine: [MIT-licensed coding engine](https://github.com/anomalyco/opencode) by AnomalyCo — MIT License
- TaskVeda launcher, configuration and documentation: TaskVeda

## License

MIT, in two layers:

- **Engine:** MIT License © 2025 opencode — see [LICENSE](LICENSE), included in full.
- **TaskVeda AI** (launcher, installers, configuration templates and documentation):
  MIT License © 2026 TaskVeda — see [LICENSE-TASKVEDA.md](LICENSE-TASKVEDA.md).

---
Built by [TaskVeda](https://www.taskveda.in) · Your Career. Our Mission.
