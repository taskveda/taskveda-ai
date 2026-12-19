# TaskVeda AI — 4-type licence system (design)

Date: 2026-12-19

## Intent

TaskVeda AI ships through a public GitHub repo and a public download ZIP. The owner sells access to a paid accelerator, gives temporary access to mentors, and offers a one-week shared trial. Access must be controllable without shipping any key, hash, or licence data that a crawler could take from GitHub.

## Goals

- Four key roles: **owner (1)**, **mentor (5–6)**, **trial (1 shared key, 1 week)**, **paid (one unique key per student, one-time redemption)**.
- Owner can revoke a paid student's or mentor's access from a private Sheet — no touching the student's machine.
- One paid key redeems once, on one device; a second person cannot redeem it.
- No key, key hash, trial list, or licence secret in the public GitHub repo or public ZIP.
- A revoked key cannot activate again.

## Non-goals / anti-goals

- Not "mathematically uncrackable" local software. If a user has the binary, they can patch a local check. Anti-goal: pretending otherwise.
- Not a payment gateway, offer-letter generator, or student portal (separate work).
- Not automatic key delivery by email (existing `admin/license-automation.gs` can be reused later, but is out of scope here).

## Constraints

- Repo `taskveda/taskveda-ai` is public; downloaded ZIP is public.
- Apps Script Web App + Google Sheet is the available server (standard library, no paid infra).
- Students paste a key into the terminal on first run (existing UX must be kept).
- macOS/Linux POSIX launcher and Windows `.cmd` + PowerShell activation must both work.

## Approaches considered

1. **Public-repo hash list (current)** — offline SHA-256 validation. Rejected: keys/hashes in GitHub, no revocation, no one-time redemption, trivially patchable.
2. **Personal ZIP per student** — key hash baked into a private build. Rejected: no revocation, no one-time enforcement after delivery, hash extractable from their copy.
3. **Server-checked keys (chosen)** — private Sheet is the source of truth; launcher sends key + device ID to a private Apps Script endpoint on activation and re-checks at launch when online. Meets revocation, one-time redemption, device binding, and "nothing key-like in GitHub".

## Design

### Sheet (private, never in repo)

One spreadsheet, tabs:

- `licenses`: `key_hash | role | status | max_devices | expires_at | redeemed_device_id | note`
  - `key_hash` = SHA-256 of the typed key. Plain keys are never stored in the Sheet, repo, or ZIP.
  - `role` = `owner` | `mentor` | `trial` | `paid`
  - `status` = `active` | `revoked` | `unused`
- `activations`: `key_hash | device_id | machine_hint | activated_at | last_seen | status`

Owner key row is marked `non_revocable = true` (or equivalent note field) and has no expiry. Mentor keys are revocable by changing status. Trial key has no device cap and each activation gets `expires_at = now + 7 days`. Paid keys are pre-loaded with `status = unused`; first activation binds `redeemed_device_id` and flips to `active`.

### Endpoint (private Apps Script Web App)

`action=activate` with `{key, device_id, machine_hint}`:
1. Hash the key server-side; look up by `key_hash`.
2. If `revoked` → `revoked`.
3. If `trial` → allow many devices, return `expires_at` = now + 7 days; re-check enforces it.
4. If `paid` and `status=unused` → bind device, mark active; if already bound to a different device → `device_bound`.
5. If `owner` → allow, flag non-revocable, no expiry.
6. If `mentor` → allow, revocable by owner.
7. Return `{ok, role, expires_at, status}` and record `last_seen`.
8. `action=check` (silent at launch when online) re-validates the saved licence and returns `active`/`revoked`/`expired`.

`SHEET_ID` and a shared `ADMIN_SECRET` live in the Apps Script deployment and a local private config — never in repo. The endpoint URL itself is harmless without a valid key and may be baked into the launcher.

### Launcher changes

- Remove `config/taskveda-ai/license-hashes.txt` and `license-trials.json` from the repo and both installers; remove the local-hash activation path.
- Require endpoint config (baked into launcher or `license.endpoint` file delivered privately with the key).
- On first run: prompt for key, POST `activate`, store a device-bound encrypted licence record (`license.json`) containing role, expiry and last check.
- At every launch when online: POST `check`; if `revoked` or `expired`, block with a clear TaskVeda-branded message.
- Offline: allow the last approved record (mitigation: short re-check interval, owner-configurable).
- macOS/Linux POSIX launcher and Windows `.cmd`/`activate-license.ps1` get the same behaviour.
- Version/help continue to work before the licence prompt (already true on macOS; fixed on Windows).

### Key issuance

Owner creates the Sheet, deploys the Web App, and pre-loads:
- 1 owner key (non-revocable),
- 5–6 mentor keys,
- 1 trial key,
- N paid keys (one per student, `unused`).

Keys are generated locally with a CSPRNG, stored in a private local file outside the repo, and handed to recipients out-of-band. Only hashes go into the Sheet.

### Honest limitation

A technical user can patch a local script and keep using an already-activated copy offline. Server checks stop sharing, new activations, and revocation — but local patching cannot be prevented in a distributed binary. Mitigations: keep repo/ZIP key-free, device-bind, revoke, and (later) ship a signed/compiled build.

## Settled decisions (from builder check)

- **Expiry:** paid = forever; mentor = until owner revokes; trial = 7 days from first activation; owner = forever, non-revocable. No fixed expiry for paid/mentor.
- **Device binding:** random per-install `device.id`, bound server-side at first redemption. Sharing the key fails on a second device (one-time redemption). Copying an already-activated folder is an accepted limitation — it cannot be prevented in a distributed script; server revocation still applies at next check.
- **Cutover:** clean break. Remove legacy offline hash/trial files from repo and installers; issue new keys only. Old downloaded copies cannot be recalled but will lose the server path.
- **`action=check`:** launcher stores only `key_hash` + `role` + `expiry` + `device_id` in the encrypted local record and POSTs `{key_hash, device_id}`. Plaintext key is never written to disk.
- **`ADMIN_SECRET`:** owner-only (add/revoke/issue actions). Never sent by the launcher, never in repo/ZIP.
- **Offline/re-check:** enforce local `expiry` even offline; re-check at every online launch; default online re-check interval 24h, returned by the endpoint so the owner can change it in the Sheet without a rebuild.
- **Re-activation:** same-device re-activation is idempotent (recovers a lost `license.json` while `device.id` persists). To switch keys (trial→paid), delete `license.json` and enter the new key.

## Left to the builder

- Exact Apps Script implementation, Sheet tab layout, retry/timeout behaviour, and the encryption format for `license.json`.
- Endpoint URL delivery: baked into the launcher (harmless without a key); keys emailed privately.
- Private key list location: `~/taskveda-ai-private/` outside any repo.
