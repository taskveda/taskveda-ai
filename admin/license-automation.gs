/**
 * TaskVeda AI — automated license issuance + activation (Google Apps Script)
 *
 * WHAT IT AUTOMATES
 * - Payment webhook / admin call -> create license key -> email student -> log
 * - Student launcher -> activate key (1 device limit) -> log
 * - Optional resend by paid email
 *
 * SHEET TABS
 * 1) licenses
 *    key | student_name | email | order_id | status(active/revoked) | max_devices | created_at | notes
 * 2) activations
 *    key | device_id | machine_hint | activated_at | last_seen | status
 * 3) orders
 *    order_id | email | name | amount | payment_status | key | emailed_at | source
 *
 * DEPLOY
 * - Deploy as Web App: Execute as Me, Who has access: Anyone
 * - Put SHEET_ID, ADMIN_SECRET, DOWNLOAD_URL, SUPPORT_EMAIL below.
 *
 * CALLS
 * POST JSON { "action":"activate", "key":"...", "device_id":"...", "machine_hint":"..." }
 * POST JSON { "action":"issue", "secret":"...", "email":"...", "name":"...", "order_id":"...", "amount":"...", "source":"razorpay" }
 * POST JSON { "action":"resend", "email":"...", "order_id":"..." }
 */
const SHEET_ID = 'PUT_YOUR_SHEET_ID_HERE';
const ADMIN_SECRET = 'PUT_A_LONG_RANDOM_SECRET_HERE';
const DOWNLOAD_URL = 'https://github.com/taskveda/taskveda-ai/releases/latest'; // or private gated link
const SUPPORT_EMAIL = 'team@taskveda.in';
const PRODUCT_NAME = 'TaskVeda AI';
const DEFAULT_MAX_DEVICES = 1;

function json_(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}

function sheet_(name) {
  return SpreadsheetApp.openById(SHEET_ID).getSheetByName(name);
}

function norm_(v) { return String(v || '').trim(); }
function lower_(v) { return norm_(v).toLowerCase(); }

function makeKey_() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  const bytes = Utilities.generateCryptoRandomValues ? Utilities.generateCryptoRandomValues(16) : null;
  let out = 'TVAI-2026-';
  for (let i = 0; i < 16; i++) {
    if (i > 0 && i % 4 === 0) out += '-';
    const v = bytes ? bytes[i] : Math.floor(Math.random() * 256);
    out += chars.charAt(v % chars.length);
  }
  return out;
}

function findRowBy_(sh, colIndex1, value) {
  const rows = sh.getDataRange().getValues();
  const needle = lower_(value);
  for (let i = 1; i < rows.length; i++) {
    if (lower_(rows[i][colIndex1 - 1]) === needle) return { row: i + 1, values: rows[i] };
  }
  return null;
}

function sendKeyEmail_(email, name, key, orderId) {
  const subject = `Your ${PRODUCT_NAME} license key (TaskVeda)`;
  const safeName = name || 'there';
  const body =
`Hi ${safeName},

Your payment is confirmed. Here is your ${PRODUCT_NAME} access.

License key: ${key}
Order ID: ${orderId || '-'}

Download/install:
${DOWNLOAD_URL}

Quick setup (macOS/Linux):
1. Download and install TaskVeda AI
2. Open a NEW terminal
3. Run: taskveda
4. Paste your license key when asked (one-time activation)

Quick setup (Windows):
1. Download and install TaskVeda AI
2. Open a NEW PowerShell window
3. Run: taskveda
4. Paste your license key when asked (one-time activation)

Important:
- This license key is for 1 student and 1 device only.
- Do not share, forward, screenshot, or resell this key.
- If this key is copied or misused, your TaskVeda AI license will be suspended/revoked.
- If you face any issue, reply to this email or contact ${SUPPORT_EMAIL}.

Built by TaskVeda
Your Career. Our Mission.
https://www.taskveda.in`;
  MailApp.sendEmail(email, subject, body);
}

function issue_(body) {
  if (norm_(body.secret) !== ADMIN_SECRET) return json_({ ok: false, error: 'unauthorized' });
  const email = lower_(body.email);
  const name = norm_(body.name);
  const orderId = norm_(body.order_id) || ('ORD-' + Date.now());
  const amount = norm_(body.amount);
  const source = norm_(body.source) || 'manual';
  if (!email) return json_({ ok: false, error: 'missing_email' });

  const licenses = sheet_('licenses');
  const orders = sheet_('orders');

  // Idempotent: if order already issued, return existing key
  const existingOrder = findRowBy_(orders, 1, orderId);
  if (existingOrder && norm_(existingOrder.values[5])) {
    return json_({ ok: true, status: 'already_issued', key: norm_(existingOrder.values[5]), order_id: orderId });
  }
  // If same email already has active key, reuse (avoid duplicates)
  const licRows = licenses.getDataRange().getValues();
  for (let i = 1; i < licRows.length; i++) {
    if (lower_(licRows[i][2]) === email && lower_(licRows[i][4]) === 'active') {
      const existingKey = norm_(licRows[i][0]);
      if (!existingOrder) orders.appendRow([orderId, email, name, amount, 'paid', existingKey, new Date(), source]);
      else orders.getRange(existingOrder.row, 6).setValue(existingKey);
      sendKeyEmail_(email, name, existingKey, orderId);
      if (existingOrder) orders.getRange(existingOrder.row, 7).setValue(new Date());
      return json_({ ok: true, status: 'reused_existing_key', key: existingKey, order_id: orderId });
    }
  }

  const key = makeKey_();
  licenses.appendRow([key, name, email, orderId, 'active', DEFAULT_MAX_DEVICES, new Date(), source]);
  if (existingOrder) {
    orders.getRange(existingOrder.row, 6).setValue(key);
    orders.getRange(existingOrder.row, 7).setValue(new Date());
    orders.getRange(existingOrder.row, 5).setValue('paid');
  } else {
    orders.appendRow([orderId, email, name, amount, 'paid', key, new Date(), source]);
  }
  sendKeyEmail_(email, name, key, orderId);
  return json_({ ok: true, status: 'issued', key: key, order_id: orderId });
}

function activate_(body) {
  const key = norm_(body.key);
  const deviceId = norm_(body.device_id);
  const hint = norm_(body.machine_hint).slice(0, 120);
  if (!key || !deviceId) return json_({ ok: false, error: 'missing_fields' });

  const licenses = sheet_('licenses');
  const activations = sheet_('activations');
  const lic = findRowBy_(licenses, 1, key);
  if (!lic) return json_({ ok: false, error: 'invalid_key' });
  const status = lower_(lic.values[4]);
  const maxDevices = Number(lic.values[5] || DEFAULT_MAX_DEVICES);
  if (status !== 'active') return json_({ ok: false, error: 'revoked' });

  const rows = activations.getDataRange().getValues();
  let count = 0;
  for (let i = 1; i < rows.length; i++) {
    if (lower_(rows[i][0]) === lower_(key) && lower_(rows[i][5]) === 'active') {
      count++;
      if (norm_(rows[i][1]) === deviceId) {
        activations.getRange(i + 1, 5).setValue(new Date());
        return json_({ ok: true, status: 'active', message: 'already_activated' });
      }
    }
  }
  if (count >= maxDevices) return json_({ ok: false, error: 'device_limit_reached' });
  activations.appendRow([key, deviceId, hint, new Date(), new Date(), 'active']);
  return json_({ ok: true, status: 'active', message: 'activated' });
}

function resend_(body) {
  if (norm_(body.secret) !== ADMIN_SECRET) return json_({ ok: false, error: 'unauthorized' });
  const email = lower_(body.email);
  const orderId = norm_(body.order_id);
  if (!email || !orderId) return json_({ ok: false, error: 'missing_email_or_order_id' });
  const orders = sheet_('orders');
  const row = findRowBy_(orders, 1, orderId);
  if (!row || lower_(row.values[1]) !== email) return json_({ ok: false, error: 'not_found' });
  const key = norm_(row.values[5]);
  const name = norm_(row.values[2]);
  if (!key) return json_({ ok: false, error: 'not_issued' });
  sendKeyEmail_(email, name, key, orderId);
  orders.getRange(row.row, 7).setValue(new Date());
  return json_({ ok: true, status: 'resent' });
}

function doPost(e) {
  try {
    const body = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    const action = lower_(body.action);
    if (action === 'activate') return activate_(body);
    if (action === 'issue') return issue_(body);
    if (action === 'resend') return resend_(body);
    return json_({ ok: false, error: 'bad_action' });
  } catch (err) {
    return json_({ ok: false, error: 'server_error' });
  }
}
