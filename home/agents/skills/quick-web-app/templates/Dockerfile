# syntax=docker/dockerfile:1

FROM node:24-alpine AS build
WORKDIR /app
COPY mise.toml package.json pnpm-lock.yaml pnpm-workspace.yaml ./
# pnpm at the version mise.toml pins. Dependency install scripts run only as pnpm-workspace.yaml's
# allowBuilds says: better-sqlite3's would try to compile it (no Python or compiler in this image),
# and its prebuilt binaries load without it.
RUN npm install -g "pnpm@$(sed -n 's/^pnpm *= *"\([^"]*\)".*/\1/p' mise.toml)" --no-audit --no-fund \
  && pnpm install --frozen-lockfile
COPY . .
# The server bundle carries better-sqlite3's prebuilt binaries for every platform; this image only
# ever runs the Alpine (musl) ones.
RUN pnpm run build \
  && find .output/server/node_modules/better-sqlite3/prebuilds -type f ! -name 'linuxmusl-*' -delete
# The server bundle in .output is self-contained; scripts/migrate.mjs only needs drizzle-orm and
# better-sqlite3, at the versions installed above. The store stays outside /runtime so it isn't
# copied into the image.
RUN mkdir /runtime && cp pnpm-workspace.yaml /runtime/ \
  && node -e "const v=n=>require('./node_modules/'+n+'/package.json').version;require('fs').writeFileSync('/runtime/package.json',JSON.stringify({private:true,dependencies:{'drizzle-orm':v('drizzle-orm'),'better-sqlite3':v('better-sqlite3')}}))" \
  && cd /runtime \
  && pnpm install --prod --store-dir /tmp/runtime-store \
  && sqlite=$(realpath node_modules/better-sqlite3) \
  && rm -rf "$sqlite/deps" "$sqlite/src" \
  && find "$sqlite/prebuilds" -type f ! -name 'linuxmusl-*' -delete

FROM node:24-alpine
WORKDIR /app
# DATABASE_PATH: the SQLite file in the volume of Coolify's SQLite resource, mounted here.
ENV NODE_ENV=production PORT=3000 HOST=0.0.0.0 DATABASE_PATH=/var/lib/sqlite/database.sqlite
COPY --from=build /runtime/node_modules ./node_modules
COPY --from=build /app/.output ./.output
COPY package.json ./
COPY drizzle ./drizzle
COPY scripts ./scripts
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
  CMD wget -qO- http://127.0.0.1:3000/ >/dev/null || exit 1
CMD ["sh", "-c", "node scripts/migrate.mjs && exec node .output/server/index.mjs"]
