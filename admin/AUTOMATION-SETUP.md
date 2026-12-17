# TaskVeda AI — No-manual-work setup

## Goal
No manual key sending. No manual student help.

- Payment confirmed -> license key auto-created -> email auto-sent to student
- Student installs -> runs `taskveda` -> pastes key once -> auto-activated
- If key is misused -> you revoke in Sheet

## 1) Create Google Sheet
Create a sheet with 3 tabs:

### licenses
`key | student_name | email | order_id | status | max_devices | created_at | notes`

### activations
`key | device_id | machine_hint | activated_at | last_seen | status`

### orders
`order_id | email | name | amount | payment_status | key | emailed_at | source`

## 2) Deploy Apps Script
1. Open sheet -> Extensions -> Apps Script
2. Paste `admin/license-automation.gs`
3. Set:
   - `SHEET_ID`
   - `ADMIN_SECRET` (long random string)
   - `DOWNLOAD_URL` (your private download link / release link)
   - `SUPPORT_EMAIL`
4. Deploy -> New deployment -> Web app
   - Execute as: Me
   - Who has access: Anyone
5. Copy the Web App URL (this is your endpoint)

## 3) Connect payment (one-time)
When payment is successful, send a POST request to the Web App URL:

```json
{
  "action": "issue",
  "secret": "YOUR_ADMIN_SECRET",
  "email": "student@example.com",
  "name": "Student Name",
  "order_id": "PAYMENT_ID",
  "amount": "4999",
  "source": "razorpay"
}
```

This will:
- create a unique key (or reuse existing active key for same email)
- save to Sheet
- email the student automatically

### Razorpay
Use Razorpay webhook/payment capture automation (or Make/Zapier/Pabbly) to call the endpoint on successful payment.

### No-code fallback
If you don't have webhook setup: use Google Forms/Sheet + Apps Script trigger, or a simple internal admin form that calls `issue`.

## 4) Student flow (automatic)
Student receives email with key + download link.
Then:
1. Install TaskVeda AI
2. Run `taskveda`
3. Paste license key once

Activation is automatic.

## 5) Launcher config (paid batch package)
Set the endpoint for the paid package:

```bash
export TASKVEDA_LICENSE_ENDPOINT="https://script.google.com/macros/s/.../exec"
export TASKVEDA_LICENSE_REQUIRED=1
```

Or create `~/taskveda-ai/license.required` and set endpoint in the distributed launcher.

## 6) Revoke / support
- Revoke: set `licenses.status` to `revoked`
- Device limit: default 1
- Resend key (API): action `resend` with `email` + `order_id`

## Notes
- 50 students is well within Apps Script email/quota limits.
- This blocks casual sharing; it cannot make local files physically impossible to copy.
- Keep repo/package private and use per-student watermarked downloads.
