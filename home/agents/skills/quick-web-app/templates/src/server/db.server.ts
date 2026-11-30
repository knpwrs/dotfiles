import Database from 'better-sqlite3';
import { drizzle } from 'drizzle-orm/better-sqlite3';

import * as schema from '#/db/schema';
import { openDatabase } from '../../scripts/sqlite.mjs';

// One SQLite connection per server process, reused across requests (better-sqlite3 is
// synchronous and safe to share). See scripts/sqlite.mjs for how the file is opened.
const sqlite: Database.Database = openDatabase();

export const db = drizzle(sqlite, { schema });
