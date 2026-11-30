# End-to-end verification

Prove the app works in a real browser against the real stack. Keep the test script **outside the
project** (the session scratchpad) unless the user asks for it in the repo, so the app doesn't
gain Playwright as a dependency.

## Setup

```bash
mkdir -p "$SCRATCH/e2e" && cd "$SCRATCH/e2e" && npm init -y >/dev/null
npm i playwright        # use the cached browsers: chromium.launch({ channel: 'chrome' })
cp <skill>/references/sql-client.mjs .   # SQL access to the app's SQLite file (see below)
```

Run it twice:

1. **Production image**: `docker compose --profile prod up -d --build --wait prod`, with
   `APP_URL=http://localhost:3001`. This is what Coolify will run, including migrations on boot.
2. **Dev container**: the `app` service from plain `docker compose up`, with
   `APP_URL=http://localhost:3000`. `vite dev` hydrates slowly, which exposes hydration bugs that
   the production run hides.

For test-only accounts, the prod service takes shell overrides
(`ALLOWED_EMAILS="real@x.com,e2e@example.com" docker compose --profile prod up -d prod`). The dev
`app` service doesn't pass `ALLOWED_EMAILS` through (it reads `.env`), so add a throwaway compose
file in the scratchpad and include it with `-f docker-compose.yml -f $SCRATCH/compose.e2e.yml`:

```yaml
services:
  app:
    environment:
      ALLOWED_EMAILS: ${E2E_ALLOWED_EMAILS}
```

Bring `app` back up without it afterwards (`docker compose up -d app`).

Restart the app under test (`docker compose restart app`, or `--profile prod restart prod`) before each run. Better Auth's
rate limits are in-memory per process: 3 sign-ins per 10 s and 3 reset (setup) emails
per 60 s. Locally there is no client IP, so every request shares one bucket. A test that signs in
four times in a row gets "Too many requests", which means the limiter works. Sleep about 10.5 s
between bursts and leave a comment saying why.

## Helpers

```js
import { chromium } from 'playwright'
import { connectSql } from './sql-client.mjs'

const APP_DIR = process.env.APP_DIR ?? '/path/to/the/app'   // where docker-compose.yml is
const BASE = process.env.APP_URL ?? 'http://localhost:3001'
const MAILPIT = process.env.MAILPIT_URL ?? 'http://localhost:8025'
// The SQLite file is in a Docker volume; query it through the app container (`prod` when testing
// the production image). SQLite SQL: `?` params, booleans as 0/1. Close it in `finally`.
const db = await connectSql({ project: APP_DIR, service: process.env.SQL_SERVICE ?? 'app' })

let passed = 0
const ok = (cond, msg) => { if (!cond) throw new Error(`FAIL: ${msg}`); passed++; console.log(`  ✔ ${msg}`) }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms))

// Mailpit: find the newest unseen message to an address, return it with Text/HTML.
async function mailFor(email) {
  const res = await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:"${email}"`)}`)
  return (await res.json()).messages ?? []
}
async function waitForNewMail(email, seen, subjectPart) {
  for (let i = 0; i < 50; i++) {
    const fresh = (await mailFor(email)).filter((m) => !seen.has(m.ID) && m.Subject.includes(subjectPart))
    if (fresh.length) { seen.add(fresh[0].ID); return (await fetch(`${MAILPIT}/api/v1/message/${fresh[0].ID}`)).json() }
    await sleep(200)
  }
  throw new Error(`FAIL: no "${subjectPart}" email for ${email}`)
}
const linkIn = (msg) => msg.Text.match(/https?:\/\/\S+/)[0]
async function deleteMailFor(email) {
  const IDs = (await mailFor(email)).map((m) => m.ID)
  if (IDs.length) await fetch(`${MAILPIT}/api/v1/messages`, { method: 'DELETE', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ IDs }) })
}

// UI updates optimistically: poll the database for the committed value instead of reading once.
async function waitForDb(sql, params, pred, label) {
  for (let i = 0; i < 50; i++) { const rows = await db.query(sql, params); if (pred(rows)) return rows; await sleep(200) }
  throw new Error(`FAIL: timed out waiting for ${label}`)
}
```

Clean up in `finally` and before starting: delete test rows by a unique marker (an `e2e`
email or a far-future date), delete test users (sessions and accounts cascade), and delete the
test emails. Afterwards, query the tables and confirm they're back to their starting counts.

On failure, print every open page's `main` text. It usually explains the failure immediately,
for example "Too many requests" or "Please fill out this field".

## What to cover

- **Auth:** a signed-out visit to a protected route redirects to sign-in. A direct
  `POST /api/auth/sign-up/email` fails and creates no user (pre-hijacking is blocked). "Set up
  your account" (`/forgot-password?setup`) shows the neutral "if it can have an account" message;
  confirm the `user` row exists with `email_verified = false` and no `account` row (no password
  yet), and that the "Set up your … account" email arrived in Mailpit. Sign-in before setup fails.
  The link sets the password and `email_verified` becomes true; then sign-in works and the session
  survives a reload. Sign-out works. A wrong password shows an error. Password reset works by
  email, the old password stops working, and the new one works. A non-allowed email gets the
  neutral message with no user row and no email.
- **Resilience:** simulate the app being unreachable (a redeploy or dropped connection) with a
  signed-in page open: `page.route('**/_serverFn/**', (r) => r.abort())`. The retrying error
  screen appears, and after `page.unroute(...)` the page recovers by itself. An open edit dialog
  keeps its unsaved input through the outage. (With SQLite there's no database server to stop.)
- **Test accounts without the UI:** `POST /api/auth/request-password-reset` with an `origin`
  header, read the token from the Mailpit message (`/reset-password/<token>?…`), then
  `POST /api/auth/reset-password` with `{ token, newPassword }`.
- **Data:** each form writes the expected row (check it in the database, not just the UI). Data
  written directly with SQL shows up in the UI. Optimistic UI changes persist and stay
  after the refresh.
- **Server-side authorization:** route guards only hide UI, so attack the server function
  directly. Record `/_serverFn/` requests from a signed-in page
  (`page.on('request', …)`) and replay them with `context.request.get(url, { headers })`
  from a signed-out context. Reuse the browser's request headers without the cookie: TanStack
  Start's CSRF middleware returns a bare 403 to replays without them, which proves nothing
  about your guard. Include a control: the same replay as the real user must succeed. Expect a
  200 response whose serialized error says "Unauthorized" and contains no data.
- **SSR:** `fetch(BASE)` and check that the HTML already contains the content.
- **Secrets:** grep `.output/public` for the values (not the names) of `BETTER_AUTH_SECRET`,
  `SMTP_PASS`, and so on, and for server-only modules (`better-sqlite3`, `nodemailer`). Library
  code that mentions an env var's *name* is fine.

## Playwright pitfalls

- After a client-side navigation, `waitForURL` resolves before the new route renders, and the
  old page is still on screen. Wait for something unique to the new page, such as its heading or
  first row, before filling or counting. Otherwise you fill the old page's identically
  labeled input.
- Scope `getByText` to a role when the text repeats (`getByRole('radiogroup', { name })`), and
  use `exact: true` on table cells. Row cells contain aria-labels like "Name paid".
