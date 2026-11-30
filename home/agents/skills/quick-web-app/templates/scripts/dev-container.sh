#!/bin/sh
# Entry point for the `app` service in docker-compose.yml (local development).
# node_modules lives in a Docker volume so the container gets Linux native binaries
# instead of the host's. Reinstall only when the lockfile changes.
set -e
hash=$(sha1sum package-lock.json | cut -d' ' -f1)
if [ "$(cat node_modules/.lock-hash 2>/dev/null)" != "$hash" ]; then
  # --ignore-scripts: dependencies run no install scripts. better-sqlite3 ships prebuilt binaries
  # but also a binding.gyp, which makes npm try (and fail) to compile it without this flag.
  npm ci --ignore-scripts --no-audit --no-fund
  echo "$hash" > node_modules/.lock-hash
fi
node scripts/migrate.mjs
exec npx vite dev --host 0.0.0.0 --port 3000 --strictPort
