// Applies pending migrations from ./drizzle. Runs before the server starts in the container.
import { drizzle } from 'drizzle-orm/better-sqlite3';
import { migrate } from 'drizzle-orm/better-sqlite3/migrator';
import { fileURLToPath } from 'node:url';

import { openDatabase } from './sqlite.mjs';

const sqlite = openDatabase();
try {
  migrate(drizzle(sqlite), {
    migrationsFolder: fileURLToPath(new URL('../drizzle', import.meta.url)),
  });
  console.log('migrations applied');
} finally {
  sqlite.close();
}
