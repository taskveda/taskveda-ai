<div align="center">

<h1>TaskVeda AI</h1>

<h3>Your AI coding partner. Built for students.</h3>

<p>One command to install. Free models. Real projects.</p>

<p><img src="https://img.shields.io/badge/macOS%20%7C%20Linux%20%7C%20Windows-111111?style=flat-square" alt="macOS Linux Windows"> &nbsp;<img src="https://img.shields.io/badge/Free%20to%20start-FF6B2C?style=flat-square" alt="Free to start"></p>

<p><a href="https://github.com/taskveda/taskveda-ai/releases/latest">Download</a> &nbsp;·&nbsp; <a href="#get-started">Get started</a> &nbsp;·&nbsp; <a href="https://www.taskveda.in">taskveda.in</a></p>

</div>

---

## A professional coding agent, made for learning

TaskVeda AI turns a prompt into a working project. It is pre-configured for students: free models, a clean isolated setup, and a one-line install. No account, no credit card, no configuration.

Built for the TaskVeda 45-day AI accelerator — and useful long after it ends.

---

## Why TaskVeda AI

| | |
|:---:|:---|
| **Free from the first prompt** | A pre-configured free model works immediately. No API key required. |
| **Your setup stays untouched** | Config, sessions and cache live in their own private folder. |
| **Switch models in a second** | Type `/models` inside TaskVeda AI to choose from free models. |
| **Bring your own key, if you want** | Type `/connect` to add a provider key whenever you're ready. |
| **A real project, included** | A working Study Notes App is in the repo. Open it instantly, no install. |

---

## Get started

### macOS / Linux

```bash
curl -fsSLO https://www.taskveda.in/downloads/taskveda-ai.zip
unzip -o taskveda-ai.zip && cd taskveda-ai
chmod +x install.sh launcher/taskveda
./install.sh
```

Open a **new** terminal window, then:

```bash
taskveda
taskveda run "Build me a study notes app"
```

### Windows

```powershell
Invoke-WebRequest https://www.taskveda.in/downloads/taskveda-ai.zip -OutFile taskveda-ai.zip
Expand-Archive taskveda-ai.zip -Force
cd taskveda-ai
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Open a **new** PowerShell window, then:

```powershell
taskveda
taskveda run "Build me a study notes app"
```

Download the ZIP directly from [taskveda.in](https://www.taskveda.in/taskveda-ai.html), unzip, and run the installer from that folder.

---

## Try the sample app

No install, no network. Open [`examples/study-notes-app/index.html`](examples/study-notes-app/index.html) in any browser.

Notes, search, flashcards, dark mode — everything stays in your browser.

---

## Commands

```text
taskveda                                    Start TaskVeda AI
taskveda run "Build me a portfolio site"    Build something in one line
taskveda update                             Update models and engine
taskveda mcp list                           List MCP servers
taskveda --version                          Show version
```

Inside TaskVeda AI: `/models` to switch free models, `/connect` to add your own key.

---

## License access

For TaskVeda's paid student batches, each student activates with a personal license key.

```text
Run taskveda  →  Enter your key  →  Activated on this device  →  TaskVeda AI opens
```

One key, one student, one device. Keys are verified locally against encrypted hashes, and stored encrypted on the device. After activation, TaskVeda opens directly.

Owner setup: `admin/AUTOMATION-SETUP.md` · `admin/PRIVATE-BATCH-LICENSING.md`

---

## Everything else

<details>
<summary><b>Auto-updates</b></summary>

<br>

New free models appear automatically. Daily background refresh checks for updates (macOS/Linux); `taskveda update` does it on demand everywhere. If a default model retires, TaskVeda AI switches to a current free model automatically on macOS/Linux, or you can pick one with `/models`.

Opt out of background refresh: `TASKVEDA_NO_AUTOUPDATE=1 taskveda`

</details>

<details>
<summary><b>How isolation works</b></summary>

<br>

| Piece | Location |
|:---|:---|
| Config | `~/taskveda-ai/config-home/` |
| Sessions & data | `~/taskveda-ai/data-home/` |
| Cache | `~/taskveda-ai/cache-home/` |

Set `TASKVEDA_AI_HOME` to relocate the folder. The installer backs up an existing config before refreshing it.

</details>

<details>
<summary><b>Troubleshooting</b></summary>

<br>

| Problem | Fix |
|:---|:---|
| `taskveda: command not found` | Open a new terminal window. Until then use `~/bin/taskveda` (macOS/Linux) or `%USERPROFILE%\.local\bin\taskveda.cmd` (Windows). |
| "engine not found" on launch | Re-run the installer, then launch again. |
| Model unavailable | Run `taskveda update`, then `/models` and choose a current free model. |
| Windows blocks `install.ps1` | Run `powershell -ExecutionPolicy Bypass -File .\install.ps1`. |
| macOS blocks the binary | Run once: `xattr -d com.apple.quarantine ~/bin/taskveda-ai` |
| Something looks broken | Delete `~/taskveda-ai`, re-run the installer. A clean setup is restored. |

</details>

<details>
<summary><b>Uninstall</b></summary>

<br>

macOS / Linux:

```bash
rm -rf ~/taskveda-ai ~/bin/taskveda ~/.local/bin/taskveda ~/bin/taskveda-ai
```

Windows:

```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\taskveda-ai" -ErrorAction SilentlyContinue
Remove-Item -Force "$env:USERPROFILE\.local\bin\taskveda.cmd" -ErrorAction SilentlyContinue
```

</details>

<details>
<summary><b>Repository layout</b></summary>

<br>

```text
config/taskveda-ai/     Default config + license hashes
examples/               Study Notes App sample
launcher/               macOS/Linux + Windows launchers
install.sh / install.ps1  Installers
admin/                  License automation and setup guides
NOTICE.md / LICENSE*    Legal notices
```

</details>

---

<div align="center">

Built by <a href="https://www.taskveda.in">TaskVeda</a> · <em>Your Career. Our Mission.</em>

</div>
