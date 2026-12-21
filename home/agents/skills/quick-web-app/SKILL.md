---
name: quick-web-app
description: >
  Build a small full-stack web app on Ken's preferred self-hosted stack, from an empty or new repo
  through to a verified, Coolify-ready Docker image. Stack: TanStack Start (Nitro, Node), Tailwind
  v4, Base UI for every foundational component, a Storybook design language built first, Drizzle + SQLite (better-sqlite3) in Coolify's SQLite resource, pnpm with versions pinned by mise, self-hosted Better
  Auth (email and password, set from emailed links), Nodemailer over SMTP, SQLite and Mailpit via
  docker compose for local dev, and a Dockerfile for Coolify. Use when asked to build, scaffold, or "spin up" a
  quick app, internal tool, form, tracker, or small CRUD site, or to replace a spreadsheet or Notion
  workflow with an app. Not for adding a
  feature to an existing app with a different stack.
argument-hint: "[what the app does] [extra instructions]"
---

# Quick app

Build the app described in `$ARGUMENTS` on the stack below, end to end: scaffold, a design
language in Storybook, data model, auth, features, then prove it works in a real browser against both the dev server and the
production image, and finish with a review-and-fix loop (`review-loop` skill, including
`/security-review`). Anything in `$ARGUMENTS` overrides these defaults.

The `templates/` folder next to this file holds working, tested files from a real app built this
way (Milk Run). Copy them; don't rewrite them from memory. Replace `__APP_NAME__` (display name)
and `__APP_SLUG__` (lowercase, used for the DB name and user) everywhere.

## Defaults

| Concern | Choice |
|---|---|
| Framework | TanStack Start (React), Nitro `node-server` preset, file routes |
| Rendering | Public pages SSR (`ssr: true`). Signed-in area client-rendered (`ssr: false` on its layout route) |
| UI | Tailwind v4 + **Base UI for every foundational component** (`@base-ui/react`, not the old `@base-ui-components/react`): buttons, inputs, number fields, checkboxes, radios, selects, dialogs, menus, popovers, tooltips, tabs, toasts, forms and fields. Each is wrapped and styled once in `src/components/ui.tsx` (start from `templates/src/components/ui.tsx`); screens only use the wrappers. No other component library, and no hand-styled raw `<button>`/`<input>`/`<select>`/`<dialog>` |
| Design language | Storybook 11 (`@storybook/react-vite`, docs and a11y addons) with its own Vite config in `.storybook/`. One guide, `src/design/design-language.mdx`: foundations (color roles, type, shape, voice) and components (each `ui.tsx` wrapper and shared pattern shown live from `src/components/ui.stories.tsx`, with rules for when and how to use it). Built first, before any screen; `AGENTS.md` makes every later UI change use and extend it |
| Database | SQLite, run the way Coolify does (https://coolify.io/docs/databases/sqlite): a `peakimages/sqlite` container owns a volume and creates the file (WAL), the app mounts the volume at `/var/lib/sqlite` and opens `DATABASE_PATH` with Drizzle + `better-sqlite3` (one connection per process, `scripts/sqlite.mjs`). Migrations in `drizzle/` via drizzle-kit, applied on container start by `scripts/migrate.mjs`. Only reach for Postgres if the user asks or the app needs several app instances |
| Auth | Better Auth, self-hosted, through its Drizzle adapter on the same SQLite database. Email and password with **no sign-up endpoint**: every password (including the first) is set from an emailed link, which also verifies the email. Optional `ALLOWED_EMAILS` gate |
| Email | Nodemailer over SMTP. Mailpit locally |
| Live updates | Poll with `router.invalidate()` every few seconds, plus pending changes laid over the loaded rows for instant feedback ([references/pending-changes.md](references/pending-changes.md); not `useOptimistic`, which flickers). Don't add a realtime service for small apps |
| Local dev | Everything in Docker: `docker compose up` runs SQLite, Mailpit, and the app (`vite dev` with hot reload, source bind-mounted) on :3000. Ken develops in Docker, so don't make him run Node on the host |
| Deploy | Coolify: Dockerfile build pack, plus a Coolify SQLite database resource whose volume is mounted into the app. Single instance |
| Tool versions | mise: `mise.toml` pins Node (major, matching the `node:<major>-alpine` images) and pnpm (exact, latest release). The Dockerfile and dev container read the pnpm version from it |
| Package manager | pnpm. Settings in `pnpm-workspace.yaml` (pnpm 11+ ignores `.npmrc` for them), including `allowBuilds`, the list of dependency install scripts that may run. Never npm or npx in the app (`pnpm dlx`) |
| Web platform | Chrome's Modern Web Guidance (https://developer.chrome.com/docs/modern-web-guidance): best-practice guides for HTML, forms, CSS, UI patterns, accessibility and performance, with Baseline data. `AGENTS.md` sets the Baseline target (default **Baseline Widely available**). Base UI still supplies every component; the guidance governs the markup, forms, layout and performance around them |
| Lint and format | oxlint (recommended `correctness` rules; `typescript`, `unicorn`, `oxc`, `react` plugins) and oxfmt (2 spaces, single quotes, Tailwind class sorting, otherwise defaults), plus React Doctor (`pnpm run doctor`: React, TanStack route, accessibility and security rules; `--no-score`, so nothing is uploaded but the dependency list for Socket.dev's check). Configs in `templates/` |

Ask only about decisions the request leaves open that change the build: who signs in (nobody,
anyone, or an allowlist), what is public versus signed-in, and the data model. Don't ask about the
defaults above. Read the docs for the installed versions before writing code for a library whose
API you are unsure of: Base UI (`https://base-ui.com/llms.txt`, then the component's `.md`) and
Better Auth (`https://better-auth.com/docs/llms.txt`).

Before writing a kind of UI or CSS you haven't checked this session (a form, a layout, a list,
images, a loading state, motion, dark mode), look up the matching Modern Web Guidance guide and
follow it. It's an npm CLI; run it with `pnpm dlx`, never `npx`:

```bash
pnpm dlx modern-web-guidance@latest search "sign-in form with email and password"   # JSON: id, description, category, featuresUsed
pnpm dlx modern-web-guidance@latest retrieve <guide-id>                             # the guide as Markdown
```

The catalog is at https://developer.chrome.com/docs/modern-web-guidance/guides.md.txt. Only use a
feature beyond the Baseline target in `AGENTS.md` behind `@supports` or feature detection, with
the plain version as the fallback; load a polyfill only where the feature is missing, never
unconditionally. Leave volatile and origin-trial features off. **Base UI wins for its own
components**: the dialog, tooltip, menu and popover guides recommend native `<dialog>`, `popover`,
invoker commands and anchor positioning, but here those come from Base UI's parts (which already
handle focus, dismissal, scroll lock and ARIA). Use those guides only to check what the wrappers
leave to you: labels and headings, which element gets `autofocus`, close-button wording, tap
targets, and styling.

## 1. Scaffold

Check free ports first (`lsof -nP -iTCP:<port> -sTCP:LISTEN`). Ken's machine often has dev servers
on 3000 and other Mailpits on 1025/8025. Every published port can be overridden with an env var,
and all of them are bound to 127.0.0.1 so nobody else on the network can open Mailpit and use a
set-password link.
SQLite publishes no port.

Copy `templates/mise.toml` into the repo first, replace `__PNPM_VERSION__` with
`mise latest pnpm`, then `mise trust && mise install`. Host commands in the repo then get those
versions from mise's shell activation; elsewhere, prefix them with
`mise exec node@26 pnpm@<version> --`.

```bash
# In a scratch dir, then copy into the repo (the CLI wants an empty target):
mise exec node@26 pnpm@<version> -- pnpm dlx @tanstack/cli@latest create <slug> --framework React --no-examples --no-git --no-intent \
  --no-toolchain --deployment nitro --package-manager pnpm --no-install -y
```

Copy `tsconfig.json`, `tsr.config.json`, `src/router.tsx` and `package.json` from the scaffold.
Drop the devtools packages and plugin. Don't copy the scaffold's `.npmrc` or
`pnpm-workspace.yaml`, and delete its `pnpm` field from `package.json` (pnpm 11+ ignores it): use
`templates/pnpm-workspace.yaml` instead, copied before installing anything. Delete any
`packageManager` or `devEngines.packageManager` field too: `mise.toml` is the only pin, and a
second one drifts (an older host pnpm can't switch to a newer pinned major anyway: pnpm 10 fails
with "Failed to switch pnpm" on 12). Then set the scripts:

```json
"dev": "vite dev --port 3000", "build": "vite build", "start": "node .output/server/index.mjs",
"typecheck": "tsc --noEmit", "db:generate": "drizzle-kit generate", "db:migrate": "drizzle-kit migrate",
"lint": "oxlint --deny-warnings", "lint:fix": "oxlint --fix", "fmt": "oxfmt", "fmt:check": "oxfmt --check",
"doctor": "react-doctor . --no-score --verbose",
"storybook": "storybook dev -p 6006 --host ${STORYBOOK_HOST:-127.0.0.1} --ci",
"build-storybook": "storybook build -o storybook-static"
```

```bash
pnpm add @base-ui/react better-auth @better-auth/drizzle-adapter drizzle-orm better-sqlite3 nodemailer
pnpm add -D drizzle-kit @types/better-sqlite3 @types/nodemailer dotenv oxlint oxfmt react-doctor
pnpm add -D storybook @storybook/react-vite @storybook/addon-docs @storybook/addon-a11y
```

pnpm fails an install that reaches a dependency install script `allowBuilds` doesn't list
(`ERR_PNPM_IGNORED_BUILDS`, naming the packages). Add each one to `pnpm-workspace.yaml`: `false`
unless the package can't work without its script (check its `package.json` `scripts.install` /
`postinstall`), then rerun. Never `true` for better-sqlite3 (see Gotchas). pnpm also skips
versions published in the last day (`minimumReleaseAge`), so "latest" can be a day behind npm.
pnpm 12 also lists packages that ship agent skills (the TanStack ones) under "Packages awaiting
approval". Leave them pending: the skill files are read straight from `node_modules` (see
`AGENTS.md`), and approving only adds a `permissions` block.

Keep the four Storybook packages on the same version.

Keep `better-auth` and `@better-auth/drizzle-adapter` on the same version.

Copy everything in `templates/` (including the dotfiles `.env.example`, `.dockerignore`,
`.oxlintrc.json`, `.oxfmtrc.json`, `doctor.config.json` and the `.storybook/` folder) and replace the placeholders. Run `pnpm run fmt` once after
copying, so the scaffold's own files match the formatter. `docker-compose.yml` has an `app` service for development (no profile,
so plain `docker compose up` starts it) and a `prod` service under the `prod` profile that builds
the Coolify image. The dev service runs `scripts/dev-container.sh`: it keeps `node_modules` in a
named volume (Linux native binaries, not the host's), installs the pnpm version from `mise.toml`, runs
`pnpm install --frozen-lockfile` only when `package.json`, `pnpm-lock.yaml` or `pnpm-workspace.yaml` changes, applies migrations, then starts `vite dev --host 0.0.0.0`. Then:

```bash
cp .env.example .env   # set BETTER_AUTH_SECRET=$(openssl rand -base64 32), ALLOWED_EMAILS if gated
```

`.gitignore` needs `.env`, `*.local`, `.output`, `.nitro`, `.tanstack`, `node_modules` and
`storybook-static`.
Commit `.env.example`.

The templates include `AGENTS.md` (the guide for coding agents: stack, versions, where the docs
are, commands, file map, conventions, gotchas) and `CLAUDE.md`, which only imports it
(`@AGENTS.md`) so Claude Code reads the same file. Fill in every `TODO(quick-web-app):` in `AGENTS.md`
as the app takes shape: the summary, versions from `pnpm-lock.yaml`, a file-map row per route
and feature, and the app's own rules. Before reporting, `grep -rn 'TODO(quick-web-app)' AGENTS.md src` must
print nothing. Update `AGENTS.md` whenever a later change adds a route, a convention, or a gotcha.

## 2. Design language (Storybook), before any screen

Settle how the app looks and which components it has before building screens, so every screen
is assembled from the same parts.

1. List the screens the request implies and the foundational components they need. For each
   one not yet in `ui.tsx` (tabs, menu, popover, tooltip, toast, switch, slider, accordion, …),
   find the Base UI part (`https://base-ui.com/llms.txt`, then the component's `.md`) and add a
   wrapper to `ui.tsx` styled like the others: the same `focusRing`, `inputClass`, radius,
   44px touch targets, `data-*` state styling and `dark:` variants. Retrieve the component's Modern
   Web Guidance guide too (`search "<component>"`: checkbox, tabs, accordion, menu, tooltip,
   persistent toast notifications, skeleton, …) and apply what Base UI leaves to the wrapper (see
   above). Only reach past Base UI for
   something it doesn't have (a file picker, say): then a Base UI `Button` drives a hidden native
   element. Never add a second component library.
2. Adapt the foundations in `src/design/design-language.mdx` to the app (it has a
   `TODO(quick-web-app)`): the primary hue and the other color roles, type scale, shape and spacing,
   and the voice of labels and errors. Match the docs theme colors in `.storybook/preview.tsx`
   to them.
3. Fill in the components half. Every wrapper in `ui.tsx` and every shared pattern (section
   cards, list rows, messages, anything screens will repeat) gets a story in
   `src/components/ui.stories.tsx` in every state screens will use (variants, sizes, disabled,
   invalid, open, long text), with realistic labels from the app's domain, and a section in the
   guide: `<Canvas of={Components.X} />` plus rules for when to use it, which variant for what,
   and its labeling. Stories that open overlays (dialogs, menus) use
   `parameters: { docs: { story: { inline: false, height: '320px' } } }` so they render in their
   own frame instead of covering the guide.
4. Check it: `docker compose exec app pnpm run build-storybook` passes, and with
   `docker compose exec app pnpm run storybook` (http://localhost:6006) open every story and the
   docs page in Playwright, in light and dark (a new page per scheme,
   `browser.newPage({ colorScheme: 'dark' })`, set before loading: switching a loaded page
   reloads the preview), with no console errors, and look at the screenshots. The guide renders its examples after
   load: wait until the number of `.docs-story` elements matches its component sections. Fix contrast, truncation and focus
   problems here, not later in screens.

Later, when a feature needs a new component, variant or pattern, add it to the design language
first (wrapper, story, guide section), then use it. The "Design language" section of the
`AGENTS.md` template makes this a rule for every later change; keep it.

## 3. Data model and migrations

1. Generate the auth tables:
   `pnpm dlx auth@<installed better-auth version> generate --config src/server/auth.server.ts --output src/db/auth-schema.ts -y`.
   Shell-source `.env` first so the config loads, and point `DATABASE_PATH` at an empty scratch
   file (`node -e "new (require('better-sqlite3'))('/tmp/x.sqlite').close()"`): the config opens
   the database, and `scripts/sqlite.mjs` refuses to create one.
2. Write the app tables in `src/db/schema.ts` with `drizzle-orm/sqlite-core` (see the stub for
   the SQLite type mapping). Use snake_case keys, `integer` cents for money, `YYYY-MM-DD` text
   with `CHECK (col = date(col))` for calendar dates, UUID text ids with the SQL default from the
   stub, and `CHECK` constraints for invariants. Store
   anything that changes over time but must stay fixed for past records (such as prices) on the
   parent row.
3. `docker compose up -d --wait`, then
   `docker compose exec app pnpm run db:generate --name init` and
   `docker compose exec app pnpm run db:migrate` (restarting `app` also migrates). Then check the
   schema with `docker compose exec sqlite sqlite3 database.sqlite .schema`. SQLite can't alter
   or drop most column properties in place, so later drizzle-kit migrations may rebuild a table;
   read the generated SQL.

## 4. Build features

- **Server functions** (`src/lib/*.functions.ts`): `createServerFn({ method })` then
  `.validator(fn)`. In this version it's `.validator`, not `.inputValidator`. Validate everything:
  trim strings, check integers and ranges, and check enums against a shared constant. Protect
  every private function with `.middleware([requireUser])` (from `templates/src/lib/session.ts`),
  and do authorization checks inside the query, e.g. `WHERE owner_id = context.user.id`. Throw
  `Error`s with user-readable messages; the UI shows `error.message`.
- **Server-only code** lives in `*.server.ts` files (`src/server/`). Import them only from server
  function handlers, middleware `.server()` bodies, and server routes. A route `loader` also runs
  in the browser, so it must call a server function rather than import a server module.
- **Conditional writes in one statement**, e.g. "insert the order only if its run is open":
  `insert(...).select(db.select(...).from(parent).where(and(eq(parent.id, id), eq(parent.is_open, true))))`.
  This needs every column, in table order, each `sql` field aliased with `.as()`, and untyped
  params cast (`${x}::int`).
- **Messages and banners** use `Notice` (page- or form-level) and `Message` (one line next to a
  control) from `ui.tsx`; never style an alert by hand.
- **Design language only.** Screens are built from the design language's components and
  foundations and nothing else: no one-off colors, sizes or card styles, no hand-styled
  controls. If a screen needs something new, go back to step 2 (wrapper, story, guide section),
  then use it. Before reporting, check each screen against the guide.
- **Dialogs and dropdowns**: `Modal` (Base UI Dialog, controlled `open`) and `SelectInput` (Base
  UI Select) in `ui.tsx`. A select inside a `FormField` is named by its label (tests can use
  `getByRole('combobox', { name })`). For an edit dialog, keep `editing: Row | null` in the page, render one
  `Modal`, key the form on the row id, save on submit, then close and `router.invalidate()`.
- **Edit everything**: organizers usually need to fix any field of a record, including its
  parent (moving it to another group). Build the update function to accept every field, check the
  new parent exists, and return "no longer exists" when the row is gone.
- **Printouts**: a dedicated route under the signed-in layout, `print:hidden` on layout chrome and
  controls, `break-after-page` per sheet, explicit black-on-white sheet styles. Check with
  `page.emulateMedia({ media: 'print' })` and `page.pdf()`.
- **Forms**: Base UI `Form` with `onFormSubmit(values)` and an `errors` map keyed by `Field.Root`
  `name`. Put a form-level error under a `form` key and render it yourself.
- **SSR forms** (public pages): wrap the fields in
  `<fieldset disabled={!useHydrated()} className="contents">` and disable submit until hydrated.
  Base UI's `NumberField` (and any controlled input) wipes values typed before hydration. On a
  slow connection someone can submit the wrong quantity.
- **Signed-in pages**: put them under the `ssr: false` layout (`templates/src/routes/app.tsx`).
  Sign-in, sign-out and session changes use full page loads (`window.location.assign`). Give
  every child route that has a loader `errorComponent: RouteError`
  (`templates/src/components/route-error.tsx`): routes don't inherit the parent's error component,
  and `RouteError` keeps retrying so a redeploy or database blip recovers on its own. Add the app's
  "not found" error messages to its `MISSING` set.
- **Auth is set-password-by-email.** There's no sign-up form: "Set up your account" is
  `/forgot-password?setup`. Don't add password sign-up back (account pre-hijacking; see Gotchas).
- **Live-ish data**: in the component, `setInterval(() => router.invalidate(), 5000)` while
  `document.visibilityState === 'visible'`, also triggered on `visibilitychange`, and paused while
  a dialog is open (a failed refresh would replace the page and lose unsaved input). For
  quick toggles, use the template's `usePendingChanges` (`src/lib/use-pending-changes.ts`; how
  and why in [references/pending-changes.md](references/pending-changes.md)): it shows each click at once and
  keeps it until loaded rows show it, with writes through an `enqueue` that chains them on a
  `useRef` promise (one at a time, in click order). Not `useOptimistic` (see Gotchas). Dialog saves
  use the same queue and send only changed fields. Show every failure's `error.message`. Key the
  component on the record id so pending changes reset between records.
- **Validate, don't coerce**: booleans must be `typeof x === 'boolean'` (`Boolean('false')` is
  true), dates must round-trip through `Date` (rejects `2026-02-30`), integer ids must be safe integers (`Number.isSafeInteger`).
  Refuse records the app's own rules make useless (e.g. a run dated in the past).
- **Money**: integer cents in the database and `Intl.NumberFormat` currency for display. Compute
  totals in one shared helper used by both server and client.
- **Modern web platform** (from the Modern Web Guidance HTML, forms and CSS layout guides; retrieve
  the full guide when in doubt):
  - *HTML*: `lang` on `<html>`, a `width=device-width, initial-scale=1` viewport that never
    disables zoom, one `<h1>` per view and no skipped heading levels, landmarks (`header`, `nav`,
    `main`, `footer`) in the layouts and `<search>` around search and filter controls. Buttons act,
    links navigate (a Base UI `Button render={<Link />}` for a link styled as a button). No
    clickable `div`s, no ARIA that repeats native semantics, no positive `tabindex`, no `title`
    as a tooltip, and no CSS `order`/`*-reverse` that disagrees with DOM order. `width` and
    `height` on every `<img>` and `<video>`; `loading="lazy"` below the fold but never on the
    LCP image, which gets `fetchpriority="high"`; `alt=""` on decorative images. Use
    `<details>`/`<summary>` for simple disclosures. Pass runtime values to CSS as custom
    properties (`style={{ '--progress': pct }}`), not inline styling.
  - *Forms*: real `<form>` elements and a `name` on every control (Base UI `Field.Root name`).
    Submit buttons say what they do and become disabled only while a valid submit is in flight,
    not to block validation; other buttons in a form are `type="button"`. Never submit on change
    of a select, radio or checkbox. Choice controls by count: a checkbox or switch for one binary
    choice, radios for 2–5, a select for 6+, a combobox for long or dynamic lists. Every personal
    field gets an `autocomplete` token (`email`, `name`, `tel`, `street-address`, `postal-code`,
    `current-password` on sign-in, `new-password` on set and reset password, `one-time-code`) and
    the right `type`/`inputmode`/`enterkeyhint`; never `autocomplete="off"` on those, never block
    paste, never `type="number"` for codes, ZIPs or phone numbers. Identifier fields (email,
    username, codes) get `autocapitalize="none" autocorrect="off" spellcheck={false}`. Keep
    format hints in visible description text, not only in placeholders. Native constraints
    (`required`, `minLength`, `pattern`) drive Base UI's validity; validate on blur or submit, not
    on every keystroke, and after a failed submit focus the first invalid field. Inputs use
    `font-size: max(1rem, 1em)` (no iOS zoom). Ignore Enter while `event.nativeEvent.isComposing`.
    Announce results of in-place saves with `role="status"` (the `Notice` wrapper). The server
    validates everything again.
  - *CSS with Tailwind v4*: logical utilities (`ms-*`, `me-*`, `ps-*`, `pe-*`, `start-*`, `end-*`,
    `text-start`, `border-s`) over left/right; `gap-*` over margins between siblings; flex for one
    axis, grid for two, `grid-cols-[repeat(auto-fit,minmax(14rem,1fr))]` for responsive cards and
    `subgrid` to line up rows of cards; container queries (`@container` on the wrapper, `@md:` on
    children) for components that change with their space, media queries only for the page shell;
    `min-h-dvh`/`h-dvh`, never `100vh` or `w-screen` for full size; `aspect-*` on media;
    `min-w-0` on flex and grid children that hold long text; `truncate`/`line-clamp-*` instead of
    `overflow-hidden` to hide overflow, and `overflow-clip` when only clipping; `[scrollbar-gutter:stable]`
    on scroll containers that change height; `overscroll-contain` on nested scrollers;
    `text-balance` on headings and `text-pretty` on paragraphs; `field-sizing-content` on
    auto-growing textareas; `accent-*` for any native control left unstyled. Never fix a layout
    bug with `overflow-hidden`; fix the cause.
  - *Motion*: wrap non-essential animation in `motion-safe:` (or turn it off under
    `motion-reduce:`), and keep focus rings (`focus-visible:`) on everything focusable.
- **Accessibility and test hooks**: give icon-only buttons and per-row checkboxes an `aria-label`
  ("Delete Smith's order", "Smith paid"), and add `data-testid` to summary stats.

## 5. Verify

Do all of this before reporting. Quote the output.

1. `pnpm run typecheck`, `pnpm run lint`, `pnpm run fmt:check`, `pnpm run doctor`, `pnpm run build` and
   `pnpm run build-storybook` pass, and every story still renders (stories catch wrappers that
   screens changed). The "module level directive may not be preserved" warnings about Base UI's
   `'use client'` are harmless; Nitro's server build ignores `onwarn`, so leave them.
2. **Frozen install on Linux** (again after adding a dependency). The dev container's start and
   the image build both run `pnpm install --frozen-lockfile`; a lockfile out of step with
   `package.json`, or an install script missing from `allowBuilds`, fails them. Read the `app`
   logs after a restart rather than assuming it came up.
3. `docker compose up -d --wait`, wait for `curl localhost:3000`, and check that a host-side edit
   shows up without a restart (hot reload through the bind mount).
4. `docker compose --profile prod up -d --build --wait prod`. The logs must show
   `migrations applied`, and `docker compose exec prod id -un` must print `node` (the app writes
   the shared volume as an unprivileged user, as on Coolify). Then simulate a new Coolify SQLite
   resource: `docker volume create x && docker run -d --name x-sqlite -v x:/var/lib/sqlite
   peakimages/sqlite:3.54.1-v0.2.0`, wait for it to be healthy, run
   `docker run --rm -v x:/var/lib/sqlite <image> node scripts/migrate.mjs`, and check the tables.
   Also run the image *without* the volume: it must exit with "Can't open the SQLite database".
   Remove the test container and volume afterwards.
5. Run the browser e2e suite against the production image, then against the dev container. Follow
   [references/e2e.md](references/e2e.md). Each run must pass twice in a row, and the database
   and Mailpit must be clean afterwards.
6. Check that no secret values made it into `.output/public`.
7. Stop the `prod` container and anything else you started for testing; leave `docker compose up`
   (db, mailpit, app) running for the user. Never kill a process you didn't start, such as a dev
   server already running on 3000. Report it to the user instead.

## 6. Review loop

Before the loop, run `pnpm dlx modern-web-guidance@latest legacy-scan` in the repo (check its
`--help` first) and fix what it reports that falls within the Baseline target and doesn't
replace a Base UI part. Give the review subagent the "Modern web platform" rules from step 4 as
part of the background, so it checks markup and CSS against them too.

Once verification passes, invoke the `review-loop` skill over the whole app (workspace scope; the
repo usually has no commits yet, so everything is untracked). Write the background file in the
scratchpad: what the app does, who may do what, and the rules the server must enforce. A new app
with sign-in, server functions, and SQL is security-sensitive, so make sure round 1 runs
`/security-review` as well as `/code-review`. `/security-review` diffs against `origin/HEAD` and
fails in a repo with no commits or remote; tell the review subagent to do the same review by hand
in that case (auth config, session and guard middleware, every server function, SQL, Dockerfile).
Don't commit just to make it run unless the user asks. Exclude generated files from the judging
(`src/db/auth-schema.ts`, `drizzle/`, `src/routeTree.gen.ts`, `pnpm-lock.yaml`).

After the loop, if any fix changed runtime behavior, rerun the typecheck, lint, format check, `doctor`, build, and the
browser e2e suite against the dev container (and the production image if the fix touched the
Dockerfile, compose, or migrations). Update `AGENTS.md` if a fix added a rule or gotcha. Include
the loop's report (rounds, fixes, skips with reasons, open questions) in your report.

## 7. Report

Make sure `AGENTS.md` describes the finished app (no `TODO(quick-web-app)` left). Cover what was
built (routes and what each does), the stack choices that differ from the defaults, the
verification output, the review loop's results, bugs found and fixed along the way, and what's
left for production. Include this Coolify checklist:

- **New Resource > Databases > SQLite** on the same server; keep the file name
  `database.sqlite` (or set `DATABASE_PATH` to match) and start it. Enable scheduled backups on
  its **Backups** page.
- New resource from the repo with the **Dockerfile** build pack, on port 3000. Then in the SQLite
  resource, **General > Connect application**: pick the app, mount path `/var/lib/sqlite`,
  **Mount volume** (a Docker volume, not a bind mount). Keep the app at one instance.
- Env: `BETTER_AUTH_SECRET`, `BETTER_AUTH_URL` (public
  URL), `ALLOWED_EMAILS`, the `SMTP_*` settings, `MAIL_FROM`, and optionally `TRUSTED_PROXIES`
  (Traefik's IP/CIDR) so rate limiting sees real client IPs.
- Production email needs a real SMTP provider. Mailpit is local only.

Don't commit unless asked.

## Gotchas (all hit for real)

- **TanStack route options have an order.** Type inference flows from earlier properties to
  later ones: `params`, `validateSearch`, `loaderDeps`, `ssr`, `context`, `beforeLoad`, `loader`,
  then `head`, `scripts`, `headers`, then `component`. `ssr: false` above `validateSearch` still
  type-checks today but React Doctor flags it as an error; keep the order.
- **React Doctor false positives.** Base UI `Button render={<a href=… />}` links get
  `anchor-has-content` (the Button's children are the text; axe agrees), and deliberately
  sequential sends (texts, emails) get `async-await-in-loop`. Check each finding against the code,
  then silence a false positive with a per-file override in `doctor.config.json`, never by turning
  the rule off everywhere. Default props that are inline functions (`format = (v) => …`) break
  `useMemo` deps: hoist them to module constants.
- **`useOptimistic` + `router.invalidate()` flickers.** `invalidate()` resolves about 10 ms before
  the refreshed rows render, so an optimistic toggle dropped when the transition ends shows the old
  value for a frame (checked → unchecked → checked). Use the pending-changes hook in
  [references/pending-changes.md](references/pending-changes.md), and test toggles with a
  MutationObserver on `aria-checked`, not just the final state.
- **Compose `environment:` beats `.env`** in the dev container: `vite.config.ts` only fills unset
  vars from `.env`. Never pass an optional var as `${VAR:-}` to the dev `app` service: an empty
  string counts as set and silently wipes the `.env` value. For a test-only override, use an extra
  compose file (see the e2e reference).
- **`vite dev` does not put `.env` into `process.env`** for server code. `templates/vite.config.ts`
  merges it with `loadEnv(mode, cwd, '')` (shell values win), and only in `serve`.
- **Password sign-up enables account pre-hijacking** (found by the security review of Milk Run).
  With sign-up open, anyone can create an account for someone else's address with a password they
  choose, then keep triggering verification emails; when the real owner clicks one, the account is
  verified with the attacker's password. The templates close this: `disableSignUp: true`, a
  `hooks.before` middleware on `/request-password-reset` creates a passwordless user for allowed
  emails, the reset link sets the first password (Better Auth creates the credential account then),
  and `onPasswordReset` sets `emailVerified`. The setup page answers the same way for every email,
  and Better Auth rate-limits it. Test it: a direct `POST /api/auth/sign-up/email` must fail and
  create no user.
- **The Better Auth client returns `{ error }` for some failures and throws for others.** Wrap
  every call in `attempt()` from `templates/src/components/auth-shell.tsx` (it also returns
  `error.code`; branch on codes, not HTTP statuses).
- **Auth email sending is fire-and-forget** (`sendInBackground`). The setup hook still does a user
  lookup (and an insert the first time) only for allowed emails, a small timing difference that
  reviews will flag; it's rate-limited and only matters until the person finishes setup.
- **pnpm 11+ moved its settings.** `.npmrc` holds only registry and auth settings, the `pnpm`
  field in `package.json` is ignored, and `npm_config_*` env vars are ignored (`pnpm_config_*`).
  Put settings in `pnpm-workspace.yaml`, and copy it into the image before `pnpm install`.
- **Don't shell-source `.env` when `MAIL_FROM` is unquoted**: the `<` breaks it. The template quotes it.
- **TanStack Start's CSRF middleware** returns a bare `403 Forbidden` to server-function requests
  without the browser's headers. That's not your auth guard. See the e2e reference.
- **Nitro bundles the server** into `.output` (a few MB, no `node_modules`). The runtime image only
  installs `drizzle-orm` and `better-sqlite3`, pinned from the lockfile, for the migration script,
  and both copies of better-sqlite3 are pruned to the `linuxmusl` binaries. Keep it that way:
  about 300 MB instead of over 600 MB.
- **better-sqlite3's install script = compile attempt.** It ships prebuilt binaries for every
  platform (including Alpine/musl), but its install script runs `prebuild-install || node-gyp
  rebuild`, which fails without Python and a compiler. Keep it `false` in `allowBuilds`; the
  binaries load fine without it. Versions before the bundled `prebuilds/` folder (12.4 and
  older) don't work this way: use a current release.
- **Drizzle 0.45 has no `node:sqlite` driver**, and `node:sqlite` is still experimental. Use
  `better-sqlite3`.
- **Coolify's SQLite image** (`peakimages/sqlite:3.54.1-v0.2.0` for new resources) creates
  `SQLITE_DATABASES` (default `database.sqlite`) in `/var/lib/sqlite` in WAL mode, makes the
  files writable by any user, health checks them and has the `sqlite3` shell. It creates the file
  only; the app's migrations create the tables. Pin the same tag in `docker-compose.yml`.
- **Open the file with `fileMustExist`** (`scripts/sqlite.mjs`). If the volume isn't mounted, a
  plain open silently creates a new database inside the container that the next deploy deletes.
- **Turn on `foreign_keys`** per connection. SQLite ignores `REFERENCES … ON DELETE CASCADE`
  without it. Set `busy_timeout` too, so a backup or health check doesn't fail a write.
- **Storybook needs its own Vite config.** The app's `vite.config.ts` adds the TanStack Start and
  Nitro plugins, which expect a server entry; `.storybook/main.ts` points the builder at
  `.storybook/vite.config.ts` (Tailwind, React, the `#/` alias only).
- **oxfmt mangles MDX** (it formats `.mdx` as Markdown: `{/* */}` comments break the build and
  `__APP_NAME__` turns into bold). The template `.oxfmtrc.json` ignores `**/*.mdx`; replace the
  placeholders before the first `pnpm run fmt`.
- **Storybook docs pages stay light in dark mode** unless given a theme, while the stories in them
  follow the OS and turn dark, so labels and notices vanish on a white page. The template's
  `.storybook/preview.tsx` sets `parameters.docs.theme` from `prefers-color-scheme`, using the
  app's page background, text and border colors; keep those in step when the palette changes.
  Check the guide in dark mode, not only the stories.
- **Storybook MDX has no GitHub-flavored Markdown**: a `|` table renders as raw text. Use lists or
  JSX in `design-language.mdx`.
- **Storybook's dev server can write project files** over its WebSocket and MCP server, so keep
  it off the network. The `storybook` script listens on 127.0.0.1 unless `STORYBOOK_HOST` says
  otherwise. The dev container must listen on 0.0.0.0 for Docker's port forwarding, so compose
  sets `STORYBOOK_HOST=0.0.0.0` for `app` and publishes 6006 on `127.0.0.1` only, and
  `.storybook/main.ts` sets `core.allowedHosts` (without it, Storybook warns about listening on
  every interface). "Change detection unavailable: git is not available" is harmless (the
  Alpine image has no git).
- **Storybook's HMR websocket uses the container port** (6006). Overriding `STORYBOOK_PORT` loads
  the stories but drops hot reload; free 6006 instead.
- **Tailwind classes only used in `.mdx` or stories** still get generated (Tailwind 4 scans the
  project), so swatches in the design-language page can use plain class names.
- **`useHydrated` comes from `@tanstack/react-router`.**
- **Modern Web Guidance documents `npx`.** Run it as `pnpm dlx modern-web-guidance@latest …`
  instead (the app never uses npm or npx). It reads the Baseline target from the line in
  `AGENTS.md`; keep that line's wording (`This project's Baseline target is …`) so it still parses.
- **TanStack ships version-matched docs** as agent skills inside the packages
  (`node_modules/@tanstack/*/skills/**/SKILL.md`; pnpm keeps transitive packages such as
  `start-client-core` and `router-core` under `node_modules/.pnpm/node_modules/@tanstack/`). Prefer them over web docs, which describe the
  latest release.
