# __APP_NAME__: agent guide

TODO(quick-web-app): one paragraph on what the app does and who uses it (who is public, who signs in).

## Stack and documentation

Read the docs for the installed version before using an API you're unsure of. Several of these
libraries changed a lot recently, so older training data is often wrong.

TODO(quick-web-app): fill in the versions from `pnpm-lock.yaml` (major.minor is enough).

| Concern         | Choice (version)                                                                                                        | Docs                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| --------------- | ----------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Framework       | TanStack Start + TanStack Router, React, Vite                                                                           | Version-matched guides ship in the packages: `node_modules/.pnpm/node_modules/@tanstack/start-client-core/skills/start-core/**/SKILL.md` (server functions, middleware, server routes, execution model), `node_modules/.pnpm/node_modules/@tanstack/router-core/skills/router-core/**/SKILL.md` (loaders, navigation, SSR, auth guards), `node_modules/@tanstack/react-start/skills/`. Web: https://tanstack.com/start/latest/docs/framework/react/overview, https://tanstack.com/llms.txt |
| Server runtime  | Nitro, `node-server` preset; output in `.output/`                                                                       | https://nitro.build/guide                                                                                                                                                                                                                                                                                                                                                                                                                            |
| UI components   | Base UI `@base-ui/react` for every foundational component (not the old `@base-ui-components/react`)                     | https://base-ui.com/llms.txt, then each component's page as Markdown, e.g. https://base-ui.com/react/components/dialog.md                                                                                                                                                                                                                                                                                                                            |
| Styling         | Tailwind CSS 4 (CSS-first config in `src/styles.css`, no `tailwind.config`)                                             | https://tailwindcss.com/docs                                                                                                                                                                                                                                                                                                                                                                                                                         |
| Database        | SQLite in Coolify's SQLite resource (`peakimages/sqlite`); Drizzle ORM with `better-sqlite3`; migrations by drizzle-kit | https://coolify.io/docs/databases/sqlite, https://github.com/peakimages/sqlite, https://orm.drizzle.team/docs/get-started-sqlite, https://orm.drizzle.team/llms.txt, https://github.com/WiseLibs/better-sqlite3/blob/master/docs/api.md, https://sqlite.org/lang.html                                                                                                                                                                                |
| Auth            | Better Auth (self-hosted, Drizzle adapter, email and password; no sign-up endpoint, passwords set from emailed links)   | https://better-auth.com/docs/llms.txt                                                                                                                                                                                                                                                                                                                                                                                                                |
| Email           | Nodemailer over SMTP; Mailpit locally                                                                                   | https://nodemailer.com/, https://mailpit.axllent.org/docs/                                                                                                                                                                                                                                                                                                                                                                                           |
| Deploy          | Docker image (`Dockerfile`) on Coolify, mounting the SQLite resource's volume at `/var/lib/sqlite`                      | https://coolify.io/docs/                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Design language | Storybook (`@storybook/react-vite`, docs and a11y addons; own Vite config in `.storybook/`)                             | https://storybook.js.org/docs, https://storybook.js.org/docs/writing-docs/mdx                                                                                                                                                                                                                                                                                                                                                                        |
| Web platform    | Modern Web Guidance (Chrome): HTML, forms, CSS, UI-pattern, accessibility and performance guides with Baseline data. `pnpm dlx modern-web-guidance@latest search "<task>"`, then `retrieve <id>` | https://developer.chrome.com/docs/modern-web-guidance, https://developer.chrome.com/docs/modern-web-guidance/guides.md.txt |
| Lint and format | oxlint (`.oxlintrc.json`), oxfmt (`.oxfmtrc.json`), React Doctor (`doctor.config.json`)                                                                   | https://oxc.rs/docs/guide/usage/linter/config.md, https://oxc.rs/docs/guide/usage/formatter/config.md, https://oxc.rs/llms.txt, https://react.doctor/docs                                                                                                                                                                                                                                                                                                                       |

This project's Baseline target is Baseline Widely available. Features newer than that need
`@supports` or feature detection with a working fallback, and polyfills load only where the
feature is missing.

`node_modules` on the host exists only after `pnpm install` there; inside the dev container it's at
`/app/node_modules` (`docker compose exec app ls node_modules/...`).

## Commands

Development runs entirely in Docker:

```bash
docker compose up                         # app :3000 (vite dev, hot reload), Mailpit :8025, SQLite
docker compose exec sqlite sqlite3 database.sqlite   # SQL shell on the app's database
docker compose exec app pnpm run typecheck
docker compose exec app pnpm run lint     # oxlint, warnings fail; lint:fix applies safe fixes
docker compose exec app pnpm run fmt      # oxfmt writes; fmt:check only checks
docker compose exec app pnpm run doctor   # React Doctor: React, TanStack and a11y checks (advisory)
docker compose exec app pnpm run build
docker compose exec app pnpm run storybook   # design language and components on :6006
docker compose exec app pnpm run build-storybook
docker compose exec app pnpm run db:generate --name <change>   # after editing src/db/schema.ts
docker compose exec app pnpm add <package>   # a package with an install script needs allowBuilds (Gotchas)
docker compose restart app                # applies new migrations (also on every start)
docker compose --profile prod up --build prod   # the production image on :3001
```

`.env` (copied from `.env.example`) holds local settings. Inside the container, compose overrides
`SMTP_HOST` to point at the `mailpit` service and sets `DATABASE_PATH`.

## Where things live

TODO(quick-web-app): add a row for every route and feature module the app adds.

| Path                                                                             | What                                                                                                                                                 |
| -------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `src/routes/app.tsx`                                                             | Signed-in layout. Client-rendered (`ssr: false`), redirects to sign-in                                                                               |
| `src/routes/sign-in.tsx`, `forgot-password.tsx`, `reset-password.tsx`            | Auth screens. `forgot-password?setup` is also new-account setup                                                                                      |
| `src/routes/api/auth/$.ts`                                                       | Better Auth HTTP handler                                                                                                                             |
| `src/lib/*.functions.ts`                                                         | Server functions                                                                                                                                     |
| `src/lib/session.ts`                                                             | `getSessionUser` and the `requireUser` middleware                                                                                                    |
| `src/lib/use-pending-changes.ts` | `usePendingChanges`: instant toggles that survive polling without flicker (not `useOptimistic`) |
| `src/components/ui.tsx`                                                          | Base UI wrappers (Button, FormField, TextInput, QuantityInput, ChoiceGroup, Checkbox, Modal, SelectInput, icons) and shared pieces (Notice, Message) |
| `src/components/ui.stories.tsx`, `src/design/design-language.mdx`, `.storybook/` | Storybook: every wrapper in every state; color, type, shape and voice                                                                                |
| `src/components/route-error.tsx`                                                 | Retrying error screen for signed-in routes (`errorComponent`)                                                                                        |
| `src/server/*.server.ts`                                                         | Server-only: Drizzle client (`db.server.ts`), Better Auth config, mailer                                                                             |
| `src/db/schema.ts`, `src/db/auth-schema.ts`                                      | App tables; auth tables (generated by `pnpm dlx auth@<better-auth version> generate`, don't hand-edit)                                                    |
| `drizzle/`                                                                       | SQL migrations. Generate, never hand-write                                                                                                           |
| `scripts/sqlite.mjs`, `scripts/migrate.mjs`, `scripts/dev-container.sh`          | Opens the SQLite file (shared by the server and migrations); migrations on container start; the dev container entry point                            |

## Conventions

- **Server functions**: `createServerFn({ method })` then `.validator(fn)`. Check the name in the
  installed version's `server-functions` guide; older versions used `.inputValidator`. Validate and
  normalize every input in the validator. Private functions use `.middleware([requireUser])`, and
  authorization goes in the query itself (`WHERE owner_id = context.user.id`). Throw `Error`s with
  messages fit to show users; the UI shows `error.message`.
- **Server-only code** goes in `*.server.ts` and is imported only from handlers, middleware
  `.server()` bodies and server routes. Route loaders run in the browser too, so they call server
  functions.
- **Rules live on the server, in the write itself** (for example a conditional `INSERT … SELECT`),
  not only in the UI.
- **Database invariants are `CHECK` constraints.** Mirror them in the validators so users get
  readable errors; map a constraint violation (`SQLITE_CONSTRAINT_CHECK`,
  `SQLITE_CONSTRAINT_FOREIGNKEY`) to a message when a partial update can hit it.
- **SQLite types**: booleans are `integer({ mode: 'boolean' })` (0/1), timestamps are
  `integer({ mode: 'timestamp' })` (Unix seconds), ids are UUID text with a SQL default (so rows
  inserted from the `sqlite3` shell get one too). In raw `sql` fragments, use SQLite functions
  (`unixepoch()`, no `::casts`, `0`/`1` for booleans) and `.mapWith(Boolean)` for boolean results.
- **One connection per process** (`scripts/sqlite.mjs`): WAL, `busy_timeout = 5000`,
  `synchronous = NORMAL`, `foreign_keys = ON` (SQLite leaves foreign keys off by default, so
  `ON DELETE CASCADE` depends on it). better-sqlite3 is synchronous; keep queries small.
- **Money** is integer cents; **calendar dates** are `YYYY-MM-DD` text (add a `CHECK (col = date(col))`).
  Anything that depends on "today" uses an explicit time zone, because containers run in UTC.
- **Data freshness** on signed-in pages: poll with `router.invalidate()` while the tab is visible.
  Pause polling while a dialog is open (a failed refresh would replace the page and lose unsaved
  input). Quick toggles show at once through `usePendingChanges`
  (`src/lib/use-pending-changes.ts`: pending changes laid over the loaded rows until loaded rows
  show them) and a write queue (one request at a time, in click order), then
  `router.invalidate()`; dialog saves go through the same queue and send only the
  fields that changed. Every action shows failures (`error.message`). Signed-in routes with a
  loader set `errorComponent: RouteError`, which keeps retrying.
- **Forms**: Base UI `Form` with `onFormSubmit(values)` and an `errors` map keyed by field `name`;
  form-level errors go under `form`. Server-rendered forms stay disabled until hydrated
  (`useHydrated`), because Base UI's NumberField wipes values typed before hydration.
- **Base UI for every foundational component.** Buttons, inputs, number fields, checkboxes,
  radios, selects, dialogs, menus, popovers, tooltips, tabs, toasts, forms and fields all come
  from `@base-ui/react`, wrapped and styled once in `src/components/ui.tsx`. Screens use those
  wrappers; they don't style raw `<button>`, `<input>`, `<select>` or `<dialog>` elements or pull
  in another component library. Base UI handles focus, keyboard, ARIA and labeling (a
  `FormField` label names the control inside it). Only for something Base UI lacks (a file
  picker, say) does a Base UI `Button` drive a hidden native element.
- **Modern web platform.** Before writing a kind of UI or CSS for the first time (a form, a layout,
  images, a loading state, motion), run `pnpm dlx modern-web-guidance@latest search "<what you're
  building>"` and `retrieve` the best guide, and follow it within the Baseline target. Base UI
  wins for its own components: where a guide says to use native `<dialog>`, `popover`, invoker
  commands or anchor positioning, keep the Base UI part and take only what it leaves to the
  wrapper (labels, headings, autofocus, tap targets, styling). In short: semantic landmarks and
  one `<h1>` per view; buttons act and links navigate; `autocomplete` tokens, `inputmode` and a
  `name` on every form field, no paste blocking, validation on blur or submit, focus the first
  invalid field after a failed submit; `width`/`height` on images, `loading="lazy"` only below
  the fold; logical Tailwind utilities (`ms-*`, `ps-*`, `text-start`), `gap-*`, container
  queries (`@container`, `@md:`) for components, `dvh` instead of `vh`, `min-w-0` on flex
  children with long text, no `overflow-hidden` to paper over layout bugs; `motion-safe:` for
  non-essential animation.
- **UI**: give icon-only buttons and per-row controls an `aria-label` that names the row.
- **Printing**: use `print:` variants. `src/styles.css` forces black on white in print, even in
  dark mode.
- **Style is whatever oxfmt outputs**: two-space indent, single quotes, semicolons, 100 columns,
  Tailwind classes sorted (including inside `cx(...)`). Don't hand-format or fight it.

TODO(quick-web-app): add the app's own rules (business rules, time zones, who may do what).

## Design language (required for all UI)

The design language lives in Storybook (`docker compose exec app pnpm run storybook`, then
**Design language > Guide** at http://localhost:6006). It has two halves: foundations (color
roles, type, shape and spacing, voice) and components (every wrapper in `src/components/ui.tsx`
plus shared patterns such as section cards and messages, each shown live with rules for when and
how to use it). Source: `src/design/design-language.mdx` and `src/components/ui.stories.tsx`.

- **Build every screen from it.** Read a component's section before using it, and use it as the
  section says (`Notice` for page- or form-level news and errors, `Message` for a line next to a
  control, the section-card classes for surfaces). Use only its components and variants, its color roles, its surface classes and
  its message styles.
- **No one-off UI.** No new colors, font sizes, radii, shadows or spacing outside the scale, no
  hand-styled buttons, inputs, selects or dialogs, no other component library.
- **Extend it first.** If a screen needs a component, variant, state or pattern that isn't there,
  add it to the design language in the same change, before using it: a Base UI wrapper in
  `ui.tsx`, a story in `ui.stories.tsx` (every state), and a section with usage rules in the guide.
- **Change it in one place.** Changing how a component looks or behaves means updating its
  wrapper, story and guide section together.
- **Check it.** `pnpm run build-storybook` passes, and the touched stories and the guide look right
  in light and dark. A UI change that skips the design language isn't done.

## Linting and formatting

- After making code changes, run `pnpm run lint:fix`, then `pnpm run fmt`.
- Before finishing, run `pnpm run lint` (oxlint with `--deny-warnings`) and `pnpm run fmt:check`.
- Then run `pnpm run doctor` (React Doctor: hooks and render performance, TanStack route rules,
  accessibility, security patterns, dependency health). Errors fail it; warnings don't, but treat
  each new one as a finding to check: fix it, or, if it's a false positive, add the narrowest
  override (the file and the rule) to `doctor.config.json` with the reason in the commit. It runs
  with `--no-score`, so nothing about the code leaves the machine except the dependency list
  (Socket.dev's check).
- oxlint runs its recommended `correctness` rules with the `typescript`, `unicorn`, `oxc` and `react`
  plugins (React hooks rules included). Fix the code rather than disabling a rule; if a rule must
  be disabled, do it on the line with a comment that says why.

## Gotchas

- **Don't use `useOptimistic` for toggles.** `router.invalidate()` resolves a moment before the
  refreshed rows render, so the optimistic value drops back for a frame and the box flickers
  (checked → unchecked → checked). `usePendingChanges` keeps each change shown until loaded rows
  show it.
- **The SQLite file must already exist.** In Docker it's created by the `sqlite` service
  (`peakimages/sqlite`, the image Coolify uses) in the shared volume; the app opens it with
  `fileMustExist` and refuses to start without it, instead of writing to the container's own
  filesystem and losing data on the next deploy.
- **Node and pnpm come from mise** (`mise.toml`; run `mise install` after it changes). The
  Dockerfile and `scripts/dev-container.sh` read the pnpm version from it, so change versions
  there only (and the `node:<major>-alpine` tags with node's major). pnpm settings live in
  `pnpm-workspace.yaml`, not `.npmrc`. Never add, run or install packages with npm or npx (`pnpm dlx` instead); npm only installs pnpm
  itself in the images.
- **Dependency install scripts run only if `pnpm-workspace.yaml`'s `allowBuilds` lists them as
  `true`**, and an unlisted one fails the install (`ERR_PNPM_IGNORED_BUILDS`). When a new package
  hits that, add it as `false` unless it can't work without its script, then check it in Docker.
  better-sqlite3 stays `false`: it ships prebuilt binaries, and its script would try to compile it
  in the Alpine images, which have no compiler.
- **Single instance only.** SQLite is a file on one server; never run more than one app container
  against it on different hosts.

- `vite dev` doesn't load `.env` into `process.env`; `vite.config.ts` merges it, and values that are
  already set (compose `environment:`, shell) win. Don't pass optional vars to the dev `app`
  service as `${VAR:-}`, because an empty string overrides `.env`.
- **Never re-enable password sign-up.** Signing up with a password before proving the email lets
  an attacker pre-create someone's account with their own password (account pre-hijacking).
  Accounts are created by the `hooks.before` middleware on `/request-password-reset` (allowed
  emails only, no password); the emailed link sets the first password, and `onPasswordReset` marks
  the email verified. `/forgot-password?setup` is the setup page. Its message is the same for every
  address, so it doesn't reveal who can have an account.
- The Better Auth client returns `{ error }` for some failures and throws for others; wrap calls in
  `attempt()` from `src/components/auth-shell.tsx`.
- TanStack Start's CSRF protection answers server-function requests that lack browser headers with
  a bare 403. That isn't the auth guard.
- Rate limits are in memory per process (3 sign-ins per 10 s, 3 emails per 60 s). Restart the app
  between automated auth test runs.

## Verifying changes

Run typecheck, lint, the format check, `doctor`, the build and `build-storybook`, then exercise the change in a real browser against `docker compose up`
(Playwright works well; read emails through Mailpit's API at http://localhost:8025/api/v1). Check
writes in the database (`docker compose exec sqlite sqlite3 database.sqlite`), not just the UI. Leave the database and Mailpit as you found them.

## Deployment

See README.md: Coolify, Dockerfile build pack, the SQLite resource (volume mount, backups), and the environment
variable table. The container applies migrations on start.
