# 04 — Build & Crash History (REA source-based investigation)

Scope: read-only from `~/taskveda-fork` (local OpenCode fork, branch `dev`) and
`~/taskveda-ai-src`. No OpenCode source, launcher, or install script was modified.

## Question

1. How is OpenCode compiled into a CLI executable, and what does the TaskVeda fork
   change (`CLI_NAME`, targets, "baseline"/AVX2, branded version string)?
2. How does the newer Node Single-Executable Application (SEA) build differ —
   Node 26.4.0, `taskveda-ai` binary names, platform targets — and why does it
   avoid the Bun crashes?
3. What crash evidence exists (`Bun has crashed`, `Illegal instruction` on an
   8GB Windows laptop, Bun 1.4.5 segfault at `0xBBADBEEF`), and how did
   baseline builds and then Node SEA address it?
4. What release assets exist for `v0.1.0`?
5. What is the git state of both repositories?

## Answer

### 1. Bun build (legacy path) — `packages/cli/script/build.ts`

`build.ts` is a Bun script (`#!/usr/bin/env bun`) that calls `Bun.build(...)` with
`compile` enabled, producing a self-contained executable per target. The binary
constant is still the upstream `"opencode"` (`build.ts:21`); the output directory
name is derived as `cli-<os>-<arch>[-baseline][-musl]` while the compiled file
inside `bin/` stays `opencode` (`build.ts:231`).

Branding is injected at compile time through the `define` block:
`OPENCODE_VERSION: '<Script.version>'` and `OPENCODE_CLI_NAME: "'taskveda'"`
(`build.ts:242-243`). The CLI command spec reads that define at runtime, falling
back to `"opencode"` only if the define is absent
(`packages/cli/src/commands/commands.ts:72`), with the description
"TaskVeda AI command line interface" (`commands.ts:73`). The TUI renders the
brand plus version as `TaskVeda AI {app.version}`
(`packages/tui/src/component/error-component.tsx:213`). Note one leftover
upstream string: the `execArgv` user-agent is still
`--user-agent=opencode/${Script.channel}/${Script.version}/cli` (`build.ts:234`).

Targets are declared in `allTargets` (`build.ts:47-60`): Linux arm64/x64 (plus
musl variants), macOS arm64/x64, Windows arm64/x64. Each x64 entry has a twin
with `avx2: false`; those are the **baseline** builds. `--baseline` selects them
(`build.ts:32,69`), and the suffix is appended to both the target name and the
Bun compile target (`bun-windows-x64-baseline`, `build.ts:229,289,373`).

**baseline / AVX2:** AVX2 is an x86 SIMD instruction set extension. A normal x64
Bun compile may emit AVX2 instructions; on an older or low-end CPU without AVX2
that manifests as `SIGILL` — "Illegal instruction". `avx2: false` forces a
baseline (non-AVX2) code path so the binary runs on those CPUs. Earlier Windows install
pinned the baseline asset; the current installer pins the Node SEA zip
(`install.ps1:21,30`; commit `fe53f38` switched Windows from
`taskveda-ai-windows-x64.zip` (Node SEA), replacing the earlier `taskveda-ai-windows-x64-baseline.zip` Bun build).

### 2. Node SEA build (current path) — `build-node.ts` + `vite.node.config.ts`

`build-node.ts` still *runs under Bun* as a build driver, but the **shipped
runtime is Node.js**, not Bun:

- `NODE_VERSION = "26.4.0"` (`build-node.ts:20`). Host Node is checked for that
  exact version (`:177`); otherwise an official `node-v26.4.0-<platform>-<arch>`
  archive is downloaded from `nodejs.org/dist/v26.4.0`, SHA-256 verified against
  `SHASUMS256.txt`, and unpacked into `.cache/node` (`:186-207`).
- Targets (`build-node.ts:38-43`): Linux arm64 + x64, macOS arm64, Windows
  arm64 + x64. macOS **x64 is explicitly unsupported** by Node 26.4 SEA (`:60,64`).
- Vite bundles `src/node/index.ts` with `target: "node26"`
  (`vite.node.config.ts:293,298`), then Node's `--build-sea` turns
  `dist-node/opencode.mjs` + `sea.json` into the executable
  (`build-node.ts:131-139`). SEA warning is disabled and snapshot/code-cache
  are off (`:131-133`); mac binaries are ad-hoc codesigned (`:142`).
- Branding is again compile-time defines: `OPENCODE_VERSION` (from
  `input.version`), `OPENCODE_CLI_NAME: "taskveda"`, `OPENCODE_ARTIFACT:
  "cli-node"` (`vite.node.config.ts:281-284`).
- Output binary names are **`taskveda-ai`** (macOS/Linux) and
  **`taskveda-ai.exe`** (Windows) (`build-node.ts:122`), under
  `dist/node/cli-node-<os>-<arch>/bin/` (`:121`).

**Why this avoids Bun crashes:** the Bun build freezes a Bun runtime (with its
own JS engine) into the executable; panics in that runtime are fatal and cannot
be caught by app code. The Node SEA build embeds Node 26.4.0 instead — V8 14.6
per the cached Node CHANGELOG (`packages/cli/.cache/node/node-v26.4.0-linux-arm64/CHANGELOG.md:927`)
— so the Bun runtime is gone from the shipped binary. Installer comments say so
explicitly: "Node single-executable: no Bun, no Bun crash" (`install.sh:20`) and
"Remove any old crashing engine (old Bun / old opencode)" (`install.ps1:11`).
Baseline remains the low-end-CPU guard; Node SEA is the runtime-level fix.

### 3. Crash history and remediation chain

User-reported observations (not verbatim in repo files — see Limitations):
`panic ... Bun has crashed` on `opencode 1.18.16 / Bun 1.3.14`, `Illegal
instruction` on an 8GB Windows laptop, and a Bun 1.4.5 segfault at `0xBBADBEEF`.

Repo-visible corroboration and fixes, in order:

1. `f9461c9` "Use stable engine to prevent Bun crash on Windows and low-end
   laptops" — falls back to the stable upstream engine, deletes old branded
   binaries.
2. `fe53f38` "Fix Windows crash: install baseline TaskVeda engine and remove old
   Bun engine" — removes `%APPDATA%/opencode-ai/bin/opencode.exe`,
   `~/.opencode/bin/opencode.exe` and old `taskveda-ai.exe`, then downloads the
   **baseline** Windows asset (`install.ps1:11,21,30`) at that time — the first
   answer to `Illegal instruction` on a low-end CPU (superseded by Node SEA in
   commit `05da5ae`).
3. `7434390` "Force stable engine on Mac and Windows to prevent post-activation
   crash"; `d0f3f30` "Use TaskVeda-branded engine with stable fallback".
4. `05da5ae` "Use Node single-executable engine across Mac, Windows, Linux (no
   Bun crash)" — installers/launchers switch to the Node SEA engine; this is the
   answer to Bun panics/segfaults generally (including the `0xBBADBEEF` signature).
5. `c736276` "Bump to v0.1.6 with silent reconnect engines"; fork commit
   `5afd5934` "Silence transient reconnect overlay in TaskVeda AI TUI" also
   renamed the Node binary from `opencode2-node` to `taskveda-ai` and the
   `OPENCODE_CLI_NAME` define from `opencode2-node` to `taskveda`.
6. Fork commit `16c18bc9` "Brand all limit/upgrade messaging as TaskVeda AI"
   changed `OPENCODE_CLI_NAME` in `build.ts` from `"opencode"` to `"taskveda"`
   (211 files touched across TUI/app/i18n).

The fork also carries upstream evidence that Bun panics are real on Windows:
`packages/core/test/sqlite-bundle.test.ts:33` ("Bun.build inside `bun test`
reliably panics Bun 1.3.14"), `effect-app-node-platform.test.ts:156`,
`packages/tui/test/mini/footer.view.test.tsx:266`.

### 4. Release assets — `v0.1.0` (`taskveda/taskveda-ai`)

| Asset | Size (bytes) |
|---|---:|
| `taskveda-ai` | 218,774,864 |
| `taskveda-ai-linux-arm64.zip` | 89,301,628 |
| `taskveda-ai-linux-x64.zip` | 91,110,126 |
| `taskveda-ai-v0.1.0.zip` | 89,091 |
| `taskveda-ai-windows-x64-baseline.zip` | 151,132,758 | (legacy Bun fallback, no longer used by installer)
| `taskveda-ai-windows-x64.zip` | 235,402,820 |

`taskveda-ai` is the single macOS-arm64 executable; the `linux-*` zips and
`windows-*` zips are Node SEA directory trees; `taskveda-ai-v0.1.0.zip` is the
small installer/source bundle referenced in `README.md:41,61`.

### 5. Repository state

- `~/taskveda-fork` (`dev`): `5afd5934` Silence transient reconnect overlay in
  TaskVeda AI TUI; `16c18bc9` Brand all limit/upgrade messaging as TaskVeda AI;
  `b261d502` fix(tui): fixed right-aligned MCP status column and sidebar right padding.
- `~/taskveda-ai-src`: `c736276` Bump to v0.1.6 with silent reconnect engines;
  `05da5ae` Use Node single-executable engine across Mac, Windows, Linux (no Bun crash);
  `42a8774` Bump to v0.1.4 with TaskVeda-only limit/upgrade messaging.

Both working trees were clean (`git status --short` empty).

## Evidence

Paths are relative to the named repo; line numbers verified with `grep -n`.

| File:line | Repo | Finding |
|---|---|---|
| `packages/cli/script/build.ts:21` | fork | `const binary = "opencode"` (legacy output name) |
| `packages/cli/script/build.ts:32,47,51-60,69` | fork | `--baseline` flag; `avx2?: false` twin targets |
| `packages/cli/script/build.ts:229,231,234` | fork | Bun compile target, `bin/opencode` outfile, `opencode/...` user-agent |
| `packages/cli/script/build.ts:242-243` | fork | `OPENCODE_VERSION` + `OPENCODE_CLI_NAME: "'taskveda'"` defines |
| `packages/cli/script/build.ts:284-289,373` | fork | `-baseline` suffix in Bun compile archive/target name |
| `packages/cli/script/build-node.ts:20,38-43,60` | fork | Node 26.4.0; 5 targets; no macOS x64 |
| `packages/cli/script/build-node.ts:122,131-139,142` | fork | `taskveda-ai(.exe)`, SEA config, `--build-sea`, codesign |
| `packages/cli/script/build-node.ts:177,186-207` | fork | host Node version check; verified nodejs.org download |
| `packages/cli/vite.node.config.ts:281-284,293` | fork | branded defines; Vite `target: "node26"` |
| `packages/cli/src/commands/commands.ts:72-73` | fork | CLI name from `OPENCODE_CLI_NAME`, "TaskVeda AI command line interface" |
| `packages/tui/src/component/error-component.tsx:213` | fork | `TaskVeda AI {app.version}` branding string |
| `packages/tui/src/app.tsx:1427-1437` | fork | reconnect overlay silenced (commit `5afd5934`) |
| `packages/core/test/sqlite-bundle.test.ts:33` | fork | Bun 1.3.14 panic on Windows CI |
| `install.sh:20,25-26,33-43` | src | Node SEA install, removes old Bun engine, per-OS assets |
| `install.ps1:11,21,30,35` | src | removes old Bun engine; downloads windows-x64.zip (Node SEA) |
| `README.md:41,43,61,109` | src | release zip, direct mac binary, `taskveda --version` |
| git commits `f9461c9`, `fe53f38`, `7434390`, `05da5ae`, `c736276` | src | crash-fix chronology |
| git commits `16c18bc9`, `5afd5934` | fork | branding + rename chronology |
| `gh release view v0.1.0 --repo taskveda/taskveda-ai --json assets` | GitHub | six assets and sizes in §4 |

## How TaskVeda AI implements it

- **Build:** the fork's Bun `build.ts` injects `OPENCODE_CLI_NAME: "taskveda"` at compile time but still emits the legacy `opencode` output name; the current path is the Node SEA build (`build-node.ts` + `vite.node.config.ts`), which ships `taskveda-ai` / `taskveda-ai.exe` on a Node 26.4.0 (V8) runtime, not Bun.
- **Low-end CPUs:** baseline (`avx2: false`) twins are selected for x64 targets, and `install.ps1` now pins `taskveda-ai-windows-x64.zip` (Node SEA), which avoids Bun `Illegal instruction` entirely; the baseline zip remains only as a legacy fallback.
- **Branding/changelog:** TaskVeda commits (`16c18bc9`, `5afd5934`, `c736276`) renamed the Node binary and CLI name to the TaskVeda brand and bumped to v0.1.6 with the silent reconnect overlay.
- **Crash remediation:** both installers delete old Bun/opencode engines before installing the Node SEA engine, removing the Bun-panic/segfault class of failures entirely.

## Limitations

- The exact user-observed strings (`opencode 1.18.16`, `Bun 1.3.14` panic text,
  `Illegal instruction` on the 8GB Windows laptop, Bun `1.4.5` segfault at
  `0xBBADBEEF`) come from the investigation brief, not from the two repos.
  `Bun 1.3.14` appears only in unrelated test/spec comments in the fork; the
  other strings were not found in either working tree or git log.
- The repos prove the shipped engine is Node/V8 (cached Node 26.4.0 CHANGELOG
  cites V8 14.6); they do not explicitly document "Bun uses JavaScriptCore".
  That part of the V8-vs-Bun/JSC explanation is external context, not a
  repo-sourced claim.
- `build.ts:234` still emits an unbranded `opencode/...` user-agent — leftover
  upstream string, not part of the TaskVeda branding commits.
- `build-node.ts:38-43` defines `win32-arm64`, but no Windows-arm64 asset ships
  in `v0.1.0`; Windows installers still pin the `windows-x64-baseline` zip while
  `install.sh` uses `releases/latest` (currently v0.1.6-era engines).
- No build was run and no binary was executed; conclusions are static source,
  git history, and release-metadata based. No credentials/secrets were accessed.

## Verification

Commands run (all read-only):

```sh
cd ~/taskveda-fork && git branch --show-current && git log --oneline -3 && git status --short
cd ~/taskveda-ai-src && git log --oneline -3 && git status --short
grep -n "CLI_NAME\|taskveda-ai\|26.4.0\|avx2\|baseline" \
  ~/taskveda-fork/packages/cli/script/{build.ts,build-node.ts} \
  ~/taskveda-fork/packages/cli/vite.node.config.ts
git -C ~/taskveda-fork show --format=fuller 5afd5934 16c18bc9
git -C ~/taskveda-ai-src show --format=fuller fe53f38 f9461c9 05da5ae
gh release view v0.1.0 --repo taskveda/taskveda-ai \
  --json assets --jq '.assets[] | "\(.name)\t\(.size) bytes"'
```

All file:line citations in the Evidence table were produced by `grep -n` over
the two repos and cross-checked against `git show` diffs.
