# Private Batch Licensing (TaskVeda AI)

## Reality check (important)

There is **no absolute technical way** to make local software impossible to copy once someone has the files.
A determined person can copy a ZIP, forward a key, or patch a plain-text launcher. This is especially true because:
- this repo is a shell/PowerShell launcher layer (editable text),
- third-party engine components remain under their own licenses and must be preserved.

What we *can* do is make sharing impractical, traceable, and revocable for a paid 50-student batch.

## Recommended model (practical)

1. **Keep the repo PRIVATE.** Do not add students as GitHub collaborators.
2. **Issue one license key per paid student** (e.g. `TVAI-2026-XXXX`).
3. **Distribute a personalized package per student** (ZIP or gated download link), not repo access.
4. **Enable license activation** in the launcher (`TASKVEDA_LICENSE_REQUIRED=1` or place a `license.required` file in the TaskVeda home).
5. **Verify activations via your endpoint** (Google Apps Script template: `admin/license-endpoint.gs`).
6. **Limit devices per key** (recommended: 1, max 2).
7. **Revoke** any leaked key in the sheet.
8. **Watermark** each package (student name/email/order id in a file) so leaks are traceable.

## How the launcher gate works

- On first run (when required), launcher asks for a license key.
- It generates a local device ID (`~/taskveda-ai/device.id`).
- It calls `TASKVEDA_LICENSE_ENDPOINT` with `{action, key, device_id, machine_hint}`.
- If approved, it stores `~/taskveda-ai/license.json` and runs.
- If the key is revoked / invalid / already used on max devices, it blocks.
- Offline use is allowed after activation (local license file exists).

## Paid-batch packaging

For each student:
- set `TASKVEDA_LICENSE_ENDPOINT` in the launcher or env,
- include `license.required` in `~/taskveda-ai/` (or ship wrapper with `TASKVEDA_LICENSE_REQUIRED=1`),
- optionally pre-fill `license.key`,
- watermark with student ID.

## What this prevents

- casual forwarding of just the key (device limit)
- reuse after revocation (next check/activation fails)
- anonymous mass sharing (watermark + per-student key)

## What this does NOT prevent

- a technical user copying the already-activated folder
- patching the shell launcher to bypass the check
- sharing the underlying engine runtime (which is separately available under its own license)

## Stronger options (if needed)

- Ship a compiled TaskVeda-branded binary (not plain shell script) with signed license checks.
- Use a logged-in student portal download (one-time expiring link) instead of raw files.
- Keep the real "value" in the paid program (mentors, curriculum, reviews, community, prompts, assignments) rather than the tool alone.
