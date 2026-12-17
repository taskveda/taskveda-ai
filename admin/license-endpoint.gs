/**
 * TaskVeda AI license gate (Google Apps Script Web App)
 *
 * Sheet tabs:
 *  - licenses: key | student_name | email | status(active/revoked) | max_devices | notes
 *  - activations: key | device_id | machine_hint | activated_at | last_seen | status
 *
 * Deploy as Web App: Execute as Me, Anyone with the link.
 * POST JSON: { "action":"activate", "key":"TVAI-...", "device_id":"...", "machine_hint":"..." }
 */
const SHEET_ID = 'PUT_YOUR_SHEET_ID_HERE';

function json_(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  try {
    const body = JSON.parse(e.postData.contents || '{}');
    if (body.action !== 'activate') return json_({ ok: false, error: 'bad_action' });
    const key = String(body.key || '').trim();
    const deviceId = String(body.device_id || '').trim();
    const hint = String(body.machine_hint || '').trim().slice(0, 120);
    if (!key || !deviceId) return json_({ ok: false, error: 'missing_fields' });

    const ss = SpreadsheetApp.openById(SHEET_ID);
    const lic = ss.getSheetByName('licenses');
    const act = ss.getSheetByName('activations');
    const licRows = lic.getDataRange().getValues();
    let licRow = null;
    for (let i = 1; i < licRows.length; i++) {
      if (String(licRows[i][0]).trim() === key) { licRow = { row: i + 1, status: String(licRows[i][3]).trim().toLowerCase(), max: Number(licRows[i][4] || 1) }; break; }
    }
    if (!licRow) return json_({ ok: false, error: 'invalid_key' });
    if (licRow.status !== 'active') return json_({ ok: false, error: 'revoked' });

    const actRows = act.getDataRange().getValues();
    let count = 0;
    let found = false;
    for (let i = 1; i < actRows.length; i++) {
      if (String(actRows[i][0]).trim() === key && String(actRows[i][5]).trim().toLowerCase() === 'active') {
        count++;
        if (String(actRows[i][1]).trim() === deviceId) { found = true; act.getRange(i + 1, 5).setValue(new Date()); }
      }
    }
    if (found) return json_({ ok: true, status: 'active', message: 'already_activated' });
    if (count >= licRow.max) return json_({ ok: false, error: 'device_limit_reached' });

    act.appendRow([key, deviceId, hint, new Date(), new Date(), 'active']);
    return json_({ ok: true, status: 'active', message: 'activated' });
  } catch (err) {
    return json_({ ok: false, error: 'server_error' });
  }
}
