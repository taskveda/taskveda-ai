# TaskVeda AI

**The coding agent built for students.**

TaskVeda AI is TaskVeda's own isolated launcher and configuration layer built on top of the
open-source [OpenCode](https://github.com/anomalyco/opencode) coding agent (MIT License).
You get the same powerful engine professional developers use — pre-configured, branded,
and ready for your 45-day AI accelerator, at **zero cost** with free models.

> Honest by design: TaskVeda AI is *powered by* the open-source OpenCode engine.
> The TaskVeda launcher, configuration, curriculum integration and branding are ours;
> the underlying agent engine is OpenCode's, used under MIT terms. See [NOTICE.md](NOTICE.md).

## Run it in 2 minutes

### macOS / Linux (Terminal)

```bash
git clone https://github.com/taskveda/taskveda-ai.git
cd taskveda-ai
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
logo and UI) whenever it is present, and otherwise falls back to the stock OpenCode engine.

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

- **Default model:** `opencode/tinsel-alpha-free` — **free ($0)**, no API key needed to start.
- **More free models:** type `/models` inside TaskVeda AI — 10+ free models are available
  (DeepSeek V4 Flash Free, MiMo, Nemotron Free, …). Switch anytime, no restart games.
- **Your own key, your choice:** type `/connect` inside TaskVeda AI to add your own API key whenever you want.
- **Runs locally, isolated:** TaskVeda AI keeps its own config, sessions and cache (see below).
  Your default OpenCode setup is **never touched**, and stray API keys exported in your default
  shell are ignored — so the free model just works.

## Troubleshooting

| Problem | Fix |
|---|---|
| `taskveda: command not found` | Open a **new** terminal window (the installer added `~/bin` / `%USERPROFILE%\.local\bin` to your PATH). Until then use the full path: `~/bin/taskveda` (macOS/Linux) or `%USERPROFILE%\.local\bin\taskveda.cmd` (Windows). |
| "engine not found" on launch | Re-run the installer (`./install.sh` / `.\install.ps1`) — it installs the engine if missing — then launch again. |
| Windows blocks `install.ps1` | Use the command above: `powershell -ExecutionPolicy Bypass -File .\install.ps1` (applies to this one run only). |
| macOS says the prebuilt binary is blocked/damaged | It is macOS Gatekeeper on a downloaded binary. Run once: `xattr -d com.apple.quarantine ~/bin/taskveda-ai` |
| Free model is slow or busy | Inside TaskVeda AI, type `/models` and switch to another free model. |
| Something looks broken | Your data is isolated — delete `~/taskveda-ai` (macOS/Linux) or `%USERPROFILE%\taskveda-ai` (Windows), re-run the installer, and you get a clean TaskVeda AI. Your normal OpenCode setup is unaffected. |

## Uninstall

Removes TaskVeda AI only — your regular OpenCode setup stays untouched.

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
| Config | `~/taskveda-ai/config-home/opencode/` |
| Sessions & data | `~/taskveda-ai/data-home/opencode/` |
| Cache | `~/taskveda-ai/cache-home/opencode/` |
| Engine | your existing OpenCode binary, run with `--standalone` |

Your default OpenCode setup is **never touched** — TaskVeda AI keeps its own config,
database and cache folders, and ignores stray API keys exported in your default shell.
(Sets `TASKVEDA_AI_HOME` to relocate the base folder if needed.)

The installer will:
1. Install the OpenCode engine if it is missing (official installer)
2. Copy the TaskVeda AI config to `~/taskveda-ai/config-home/opencode/`
3. Install the `taskveda` launcher to `~/bin` and `~/.local/bin`, and add them to your PATH

## Credits

- Engine: [OpenCode](https://github.com/anomalyco/opencode) by AnomalyCo — MIT License
- TaskVeda launcher, configuration and documentation: TaskVeda

## License

MIT — see [LICENSE](LICENSE). The original OpenCode MIT notice is included in full.

---
Built by [TaskVeda](https://www.taskveda.in) · Your Career. Our Mission.
