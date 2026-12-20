# REA — TaskVeda AI server-checked licensing and installers

Read-only source investigation. Scope: `~/taskveda-ai-src` (launchers, installers, design doc) plus the
private server script `~/taskveda-ai-private/TaskVeda-Licensing.gs` (read only). `~/taskveda-fork` is the
upstream OpenCode source it is built on; nothing there was read for licensing behaviour and nothing was
modified. No OpenCode source was touched. This is TaskVeda-specific, not upstream OpenCode behaviour.

**Redaction:** no license key, no key format, no ADMIN_SECRET value, and no key hash value appears below.
The baked endpoint is described as a Google Apps Script `/macros/s/<deployment-id>/exec` URL; the literal
deployment ID is deliberately not reproduced (it is at the cited lines for anyone verifying locally).

---

## Question

1. How does the `taskveda` launcher gate access, and what local state does it keep?
2. What is the Windows equivalent, and how does `taskveda license` perform an upgrade/re-activation?
3. What does the Apps Script server enforce, and what are the four role rules?
4. What do `install.sh` / `install.ps1` actually install and remove?
5. What does the design doc specify, and where does the implementation differ from it?

---

## Answer

TaskVeda AI is a TaskVeda-branded replica of an MIT-licensed coding engine (v0.1.6) whose launchers refuse
to start the engine until a license key is accepted by a **private Google Apps Script endpoint**. The key
is sent over HTTPS together with a per-install random `device.id`; only a SHA-256 hash plus role, expiry,
name and a check timestamp are kept locally. Each launch enforces local expiry and re-checks the server at
most once per 24 hours with a short timeout; an explicit `revoked`/`expired` answer blocks the app, while
network failures fall back to the last approved local record. Windows uses a `.cmd` shim plus a PowerShell
activator with the same protocol; `taskveda license` / `activate` re-runs activation in forced mode.
The server keeps four role tabs plus an Activations tab, stores hashes only, and gates owner-only
issue/revoke actions behind an ADMIN_SECRET in Script Properties. Installers download a Node
single-executable build, delete old Bun-based engines, copy isolated config and install the launcher on PATH.

---

## Evidence

All line numbers were verified with `grep -n`. Paths are relative to `~/taskveda-ai-src` unless noted.

### POSIX launcher — `launcher/taskveda`

| Claim | Source | `grep -n` marker |
|---|---|---|
| Version 0.1.6 and support contacts | `launcher/taskveda:5-6` | `TASKVEDA_AI_VERSION`, `SUPPORT=` |
| Public endpoint baked in, env/file override | `launcher/taskveda:69-72` | `LICENSE_ENDPOINT=`, `license.endpoint` |
| Local record files | `launcher/taskveda:73-75` | `LICENSE_FILE=`, `META_FILE=`, `LICENSE_KEY_FILE=` |
| `device.id` generated once per install | `launcher/taskveda:78-85` | `DEVICE_ID=`, `uuidgen` |
| Local record read; expiry enforced offline | `launcher/taskveda:91-114` | `ACTIVATED=1`, `fromisoformat` |
| 24h recheck gate and fast timeout | `launcher/taskveda:116-132` | `86400`, `--max-time 4 --connect-timeout 2` |
| Blocked vs network-fallback behaviour | `launcher/taskveda:147-158` | `access blocked`, `network/parse error` |
| Activation POST + `needs_name` reprompt | `launcher/taskveda:162-213` | `action':'activate'`, `needs_name` |
| Encrypted record + plaintext meta write | `launcher/taskveda:220-233` | `TVAI::`, `base64.b64encode`, `last_check` |
| `taskveda license` / `activate` command | `launcher/taskveda:248-328` | `taskveda license / taskveda activate` |
| Engine handoff (`--standalone`) | `launcher/taskveda:375-379` | `--standalone` |

### Windows — `launcher/taskveda.cmd`, `launcher/activate-license.ps1`

| Claim | Source | `grep -n` marker |
|---|---|---|
| Version 0.1.6, home isolation | `launcher/taskveda.cmd:5-9` | `TASKVEDA_AI_VERSION`, `TASKVEDA_AI_HOME` |
| `license`/`activate` routed before the gate; gate before engine | `launcher/taskveda.cmd:25-32` | `goto :license`, `activate-license.ps1` |
| Forced re-activation for `taskveda license` | `launcher/taskveda.cmd:68-78` | `activate-license.ps1" force` |
| 8s POST timeout; 24h recheck; offline fallback | `launcher/activate-license.ps1:18-64` | `Timeout = 8000`, `86400`, `offline/slow` |
| Same endpoint, device/sidecar files, support line | `launcher/activate-license.ps1:2-16` | `$Endpoint`, `device.id`, `license.meta` |
| `needs_name` reprompt and activation POST | `launcher/activate-license.ps1:84-105` | `Send-Activate`, `needs_name` |
| Hash + meta written (no `license.json` write) | `launcher/activate-license.ps1:113-121` | `SHA256`, `Set-Content $metaFile` |
| `--force` / `force` / env force | `launcher/activate-license.ps1:35-37` | `TASKVEDA_LICENSE_FORCE` |

### Server — `~/taskveda-ai-private/TaskVeda-Licensing.gs`

| Claim | Source | `grep -n` marker |
|---|---|---|
| Four role tabs + Activations tab | `TaskVeda-Licensing.gs:26-28` | `ROLE_TABS`, `KEY_HEADERS`, `ACT_HEADERS` |
| `name` column added to role tabs | `TaskVeda-Licensing.gs:27,54-59` | `'name'`, `ensureSheet_` |
| Trial 7 days; recheck 24h constants | `TaskVeda-Licensing.gs:29-30` | `TRIAL_DAYS`, `RECHECK_HOURS` |
| SHA-256 hashing helper | `TaskVeda-Licensing.gs:68-71` | `function hash_` |
| Action dispatch: activate/check/issue/revoke/revoke_name | `TaskVeda-Licensing.gs:115-124` | `function doPost` |
| Revoked blocked; mentor/paid require name | `TaskVeda-Licensing.gs:141-149` | `needs_name` |
| Paid one-device redemption | `TaskVeda-Licensing.gs:151-159` | `device_bound`, `unused` |
| Mentor one active device | `TaskVeda-Licensing.gs:161-167` | `device_limit_reached` |
| Trial expiry, activation log, response fields | `TaskVeda-Licensing.gs:169-182` | `addDays_(TRIAL_DAYS)`, `recheck_hours` |
| Silent check: revoked/not_activated/expired | `TaskVeda-Licensing.gs:194-210` | `function check_`, `expired` |
| ADMIN_SECRET in Script Properties; owner-only gate | `TaskVeda-Licensing.gs:213-219` | `authorised_`, `getProperty('ADMIN_SECRET')` |
| `issue` stores hashes only | `TaskVeda-Licensing.gs:218-233` | `hash_(key)` |
| `revoke` by key; owner not revocable | `TaskVeda-Licensing.gs:235-249` | `owner_not_revocable` |
| `revoke_name` by stored name | `TaskVeda-Licensing.gs:252-279` | `function revokeName_` |

### Installers and design doc

| Claim | Source | `grep -n` marker |
|---|---|---|
| macOS/Linux release URLs and old-engine removal | `install.sh:14,23-26` | `releases/latest/download`, `rm -f` |
| Platform download matrix | `install.sh:31-40` | `Darwin-arm64`, `Linux-x86_64`, `opencode-darwin-x64.zip` |
| Config + `license.required` copy, launcher copy | `install.sh:55-68` | `license.required`, `chmod +x` |
| Idempotent PATH + version verification | `install.sh:70-89` | `TASKVEDA_AI_PATH`, `--version` |
| Windows old-engine removal list | `install.ps1:11-19` | `Remove-Item`, `.taskveda-runtime` |
| Windows Node SEA zip download | `install.ps1:21-41` | `taskveda-ai-windows-x64.zip` |
| Windows config, launcher, activator copy | `install.ps1:49-62` | `activate-license.ps1` |
| Windows user PATH + verification | `install.ps1:64-83` | `SetEnvironmentVariable`, `--version` |
| Chosen approach, key-free repo, offline rule | `docs/superpowers/specs/2026-12-19-taskveda-ai-licensing-design.md:34,62,70` | `Server-checked keys (chosen)` |
| Settled decisions (expiry, binding, check, secret) | `docs/superpowers/specs/2026-12-19-taskveda-ai-licensing-design.md:88-96` | `Settled decisions`, `ADMIN_SECRET` |

---

## How TaskVeda AI implements it

**Activation flow (both platforms).** Read `device.id`, or create one (`uuidgen` / `/proc` / Python UUID on
POSIX; `[guid]::NewGuid()` on Windows). Read the plaintext key from env (`TASKVEDA_LICENSE_KEY`) or a
`license.key` sidecar, else prompt. POST `{"action":"activate","key":…,"device_id":…,"machine_hint":…}`
(machine hint truncated to 120 chars). If the server answers `needs_name`, prompt for a name and repost.
On `ok`, store `key_hash` (SHA-256 of the typed key), `role`, `name`, `expires_at`, `device_id` and
`last_check`. POSIX writes a base64/XOR-obfuscated `license.json` plus a plaintext `license.meta`
(`launcher/taskveda:220-233`); Windows writes only `license.meta` (`activate-license.ps1:113-120`). The
plaintext key is never written to disk by either launcher.

**Launch gate.** `--version`, `--help`, `mcp` and (on Windows) `license`/`activate` are handled before the
gate, so diagnostics work unlicensed. Before handing off to the engine with `--standalone`, the launcher
checks local status/expiry and, when `now - last_check > 86400`, sends
`{"action":"check","key_hash":…,"device_id":…}`. `ok:false` → branded "access blocked" message plus
support contacts and exit 1; transport/parse failure → allow the local record.

**Role rules enforced server-side** (`TaskVeda-Licensing.gs:130-183`):

| Role | Devices | Expiry | Name | Revoke |
|---|---|---|---|---|
| owner | unlimited | none (forever) | not required | never (`owner_not_revocable`) |
| mentor | 1 active | until revoked | required | by key (`revoke`) or name (`revoke_name`) |
| trial | shared, many | now + 7 days per activation | not required | by key/name |
| paid | exactly 1, bound at first redemption | none (forever) | required | by key (`revoke`) or name (`revoke_name`) |

`issue`, `revoke` and `revoke_name` require the ADMIN_SECRET in the POST body and are checked against
Script Properties (`authorised_`); the launchers never send it. `setup()` creates the tabs and stores the
secret in the deployment, never in the repo (`TaskVeda-Licensing.gs:33-46`).

**License management command.** POSIX `taskveda license|activate` (`launcher/taskveda:248-328`) re-prompts
for a key and repeats activation, allowing a trial→paid switch; the design doc says to delete `license.json`
first for a key change (`design:96`). Windows routes `license`/`activate` to the PowerShell activator with
the `force` argument (`taskveda.cmd:68-78`), which bypasses the cached 24h check and re-activates
(`activate-license.ps1:35-37`).

**Installers.** Both download the TaskVeda Node single-executable build from GitHub Releases, explicitly
delete old Bun/opencode engines that could crash, copy `config.jsonc` / `cli.json` / `license.required`
into isolated `config-home`/`data-home`/`cache-home`, install the launcher on PATH, and verify with
`taskveda --version`. POSIX supports Darwin arm64 and Linux x64/arm64 (with a generic engine fallback);
Windows installs the `taskveda-ai-windows-x64.zip` Node SEA build (no Bun, no AVX2 crash).

**Design doc.** `docs/superpowers/specs/2026-12-19-taskveda-ai-licensing-design.md` records the rejected
hash-list and per-student-ZIP approaches, the chosen server-checked design, the Sheet schema, the rule that
the endpoint URL is harmless and may be baked in, and the settled four-role decisions.

---

## Limitations

- **Local patching is possible.** The design doc states this openly: a user with the script can patch the
  local check and keep using an already-activated copy offline (`design:84-86`). Server checks stop
  sharing, new activations and revocation — not local modification.
- **Copied activated folders work.** `device.id` persists in the copied folder; the server sees the same
  device. Accepted in `design:91`.
- **Offline window is 24h.** Revocation only takes effect on the next successful check
  (`launcher/taskveda:116-118`, `activate-license.ps1:39`).
- **`recheck_hours` is returned but ignored.** The server returns it (`TaskVeda-Licensing.gs:182,208`);
  both launchers hardcode `86400` (`launcher/taskveda:124`, `activate-license.ps1:49`). The design doc's
  "owner-configurable without a rebuild" goal (`design:95`) is not implemented.
- **Platform asymmetry.** Windows declares `$licenseFile` but never writes an obfuscated `license.json`
  (`activate-license.ps1:8,113-120`); POSIX does (`launcher/taskveda:229-232`). Windows has no endpoint
  override equivalent to `TASKVEDA_LICENSE_ENDPOINT` / `license.endpoint`
  (`activate-license.ps1:3` vs `launcher/taskveda:69-72`).
- **Obfuscation, not encryption of the meta file.** `license.meta` is plaintext JSON on both platforms;
  only `license.json` is XOR/base64 on POSIX, with a key derived from `device.id` — recoverable from the
  same machine. It keeps casual key scraping out, not a determined local attacker.
- **POSIX `taskveda license` on a fresh install** runs the normal activation gate first and then re-prompts
  in the license handler (`launcher/taskveda:162-246` then `:249-328`); a minor UX quirk, not a security issue.
- **Windows `update` is a no-op** pinned-build message (`taskveda.cmd:80-84`) while POSIX has an upgrade
  path and background model refresh (`launcher/taskveda:330-373`).
- **Key generation is UUID-derived.** `makeKey_()` (`TaskVeda-Licensing.gs:103-112`) maps characters from a
  UUID; the design doc's "CSPRNG" wording (`design:82`) is stronger than the implementation.
- **Fallback engine on POSIX.** Unsupported platforms fall back to an upstream `anomalyco/opencode` zip
  (`install.sh:39`); the launcher also falls back to a stock `opencode` binary
  (`launcher/taskveda:17-21`), which is upstream OpenCode behaviour, not TaskVeda licensing.

---

## Verification

Commands used (run from the relevant folder; all are read-only):

```sh
cd ~/taskveda-ai-src
grep -nE 'TASKVEDA_AI_VERSION|SUPPORT=|LICENSE_ENDPOINT=|needs_name|86400|--max-time 4' launcher/taskveda
grep -nE 'activate-license.ps1|goto :license|force|TASKVEDA_AI_HOME' launcher/taskveda.cmd
grep -nE '\$Endpoint|86400|needs_name|SHA256|Timeout' launcher/activate-license.ps1
grep -nE 'releases|rm -f|license.required|TASKVEDA_AI_PATH' install.sh
grep -nE 'releases|Remove-Item|license.required|SetEnvironmentVariable' install.ps1

cd ~/taskveda-ai-private
grep -nE 'ROLE_TABS|KEY_HEADERS|TRIAL_DAYS|function (doPost|activate_|check_|issue_|revoke_|revokeName_)' TaskVeda-Licensing.gs
```

Findings were cross-checked against
`docs/superpowers/specs/2026-12-19-taskveda-ai-licensing-design.md` (102 lines). The private script was
read but contains no value reproduced here. Output of this investigation is exactly one file — this document;
no source, script, or config under either repo was changed.
