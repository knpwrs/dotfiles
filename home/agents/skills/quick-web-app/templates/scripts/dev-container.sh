#!/bin/sh
# Entry point for the `app` service in docker-compose.yml (local development).
# node_modules lives in a Docker volume so the container gets Linux native binaries
# instead of the host's. Reinstall only when the dependencies change.
set -e
# pnpm at the version mise.toml pins. It stays installed until the container is recreated.
pnpm_version=$(sed -n 's/^pnpm *= *"\([^"]*\)".*/\1/p' mise.toml)
: "${pnpm_version:?mise.toml pins no pnpm version}"
if [ "$(pnpm --version 2>/dev/null)" != "$pnpm_version" ]; then
  npm install -g "pnpm@$pnpm_version" --no-audit --no-fund --loglevel=error
fi
hash=$(cat package.json pnpm-lock.yaml pnpm-workspace.yaml | sha1sum | cut -d' ' -f1)
if [ "$(cat node_modules/.lock-hash 2>/dev/null)" != "$hash" ]; then
  # Dependency install scripts run only as pnpm-workspace.yaml's allowBuilds says.
  pnpm install --frozen-lockfile
  echo "$hash" > node_modules/.lock-hash
fi
node scripts/migrate.mjs
exec pnpm exec vite dev --host 0.0.0.0 --port 3000 --strictPort
