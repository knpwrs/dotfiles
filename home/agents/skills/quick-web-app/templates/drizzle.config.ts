import { config } from 'dotenv';
import { defineConfig } from 'drizzle-kit';

config({ quiet: true });

export default defineConfig({
  schema: './src/db/schema.ts',
  out: './drizzle',
  dialect: 'sqlite',
  // Only `db:generate` runs on the host, and it doesn't open the database. Migrations run in the
  // container (scripts/migrate.mjs), against the file in the SQLite volume.
  dbCredentials: { url: process.env.DATABASE_PATH ?? '/var/lib/sqlite/database.sqlite' },
});
