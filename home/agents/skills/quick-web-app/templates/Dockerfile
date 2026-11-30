# syntax=docker/dockerfile:1

FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
# No install scripts: better-sqlite3's prebuilt binaries load without one, and its binding.gyp
# would otherwise make npm try to compile it (no Python or compiler in this image).
RUN npm ci --ignore-scripts
COPY . .
# The server bundle carries better-sqlite3's prebuilt binaries for every platform; this image only
# ever runs the Alpine (musl) ones.
RUN npm run build \
  && find .output/server/node_modules/better-sqlite3/prebuilds -type f ! -name 'linuxmusl-*' -delete

FROM node:24-alpine AS deps
WORKDIR /deps
COPY package-lock.json ./
# The server bundle in .output is self-contained; scripts/migrate.mjs only needs drizzle-orm and
# better-sqlite3, pinned to the lockfile's versions.
RUN node -e "const p=require('./package-lock.json').packages,v=n=>p['node_modules/'+n].version;require('fs').writeFileSync('package.json',JSON.stringify({private:true,dependencies:{'drizzle-orm':v('drizzle-orm'),'better-sqlite3':v('better-sqlite3')}}))" \
  && rm package-lock.json \
  && npm install --omit=dev --ignore-scripts --no-audit --no-fund \
  && rm -rf node_modules/better-sqlite3/deps node_modules/better-sqlite3/src \
  && find node_modules/better-sqlite3/prebuilds -type f ! -name 'linuxmusl-*' -delete

FROM node:24-alpine
WORKDIR /app
# DATABASE_PATH: the SQLite file in the volume of Coolify's SQLite resource, mounted here.
ENV NODE_ENV=production PORT=3000 HOST=0.0.0.0 DATABASE_PATH=/var/lib/sqlite/database.sqlite
COPY --from=deps /deps/node_modules ./node_modules
COPY --from=build /app/.output ./.output
COPY package.json ./
COPY drizzle ./drizzle
COPY scripts ./scripts
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
  CMD wget -qO- http://127.0.0.1:3000/ >/dev/null || exit 1
CMD ["sh", "-c", "node scripts/migrate.mjs && exec node .output/server/index.mjs"]
