# TaskVeda AI

**The coding agent built for students.**

TaskVeda AI is TaskVeda's own isolated launcher and configuration layer built on top of the
open-source [OpenCode](https://github.com/anomalyco/opencode) coding agent (MIT License).
You get the same powerful engine professional developers use — pre-configured, branded,
and ready for your 45-day AI accelerator, at **zero cost** with free models.

> Honest by design: TaskVeda AI is *powered by* the open-source OpenCode engine.
> The TaskVeda launcher, configuration, curriculum integration and branding are ours;
> the underlying agent engine is OpenCode's, used under MIT terms. See [NOTICE.md](NOTICE.md).

## Install

### macOS / Linux

```bash
git clone https://github.com/taskveda/taskveda-ai.git
cd taskveda-ai
./install.sh
~/bin/taskveda
```

Or download the ZIP from [Releases](https://github.com/taskveda/taskveda-ai/releases),
unzip it, then run `./install.sh` inside the folder.

**Prebuilt TaskVeda binary (macOS Apple Silicon):** download the `taskveda-ai` asset from the
[latest release](https://github.com/taskveda/taskveda-ai/releases/latest), place it at `~/bin/taskveda-ai`
and `chmod +x ~/bin/taskveda-ai`. The launcher prefers this rebranded binary (TaskVeda home-screen
logo and UI) whenever it is present, and otherwise falls back to the stock OpenCode engine.

`install.sh` will:
1. Install the OpenCode engine if it is missing (official installer)
2. Copy the TaskVeda AI config to `~/taskveda-ai/config-home/opencode/`
3. Install the `taskveda` launcher to `~/bin/taskveda`

### Windows (PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Then run (add `%USERPROFILE%\.local\bin` to your PATH, or call it by full path):

```powershell
taskveda.cmd
```

## Usage

```bash
~/bin/taskveda                        # interactive TUI
~/bin/taskveda run "Build me a study notes app"   # one-shot prompt
```

- Default model: `opencode/tinsel-alpha-free` — **free ($0)**, no API key needed
- 10+ other free models are available in `/models` (DeepSeek V4 Flash Free, MiMo, Nemotron Free, …)
- Bring your own API key anytime via `/connect` inside TaskVeda AI

## How the isolation works

| Piece | Location |
|---|---|
| Config | `~/taskveda-ai/config-home/opencode/` |
| Sessions & data | `~/taskveda-ai/data-home/opencode/` |
| Cache | `~/taskveda-ai/cache-home/opencode/` |
| Engine | your existing OpenCode binary, run with `--standalone` |

Your default OpenCode setup is **never touched** — TaskVeda AI keeps its own config,
database and cache folders, and ignores stray API keys exported in your default shell.

## Credits

- Engine: [OpenCode](https://github.com/anomalyco/opencode) by AnomalyCo — MIT License
- TaskVeda launcher, configuration and documentation: TaskVeda

## License

MIT — see [LICENSE](LICENSE). The original OpenCode MIT notice is included in full.

---
Built by [TaskVeda](https://www.taskveda.in) · Your Career. Our Mission.
