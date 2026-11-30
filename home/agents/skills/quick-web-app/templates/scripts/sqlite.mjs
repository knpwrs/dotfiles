// Opens the app's SQLite database. Shared by the server (src/server/db.server.ts) and the
// migration script, so both use the same file and settings.
//
// On Coolify the file lives in the volume of a SQLite database resource (peakimages/sqlite),
// mounted into this app at the path in DATABASE_PATH. That container creates the file (in WAL
// mode), health checks it and runs Coolify's backups. Local dev mirrors this in docker-compose.yml.
import Database from 'better-sqlite3';

export const DEFAULT_DATABASE_PATH = '/var/lib/sqlite/database.sqlite';

export function openDatabase(path = process.env.DATABASE_PATH || DEFAULT_DATABASE_PATH) {
  let db;
  try {
    // fileMustExist: a missing file means the volume isn't mounted. Creating one here would
    // write to the container's own filesystem and lose every order on the next deploy.
    db = new Database(path, { fileMustExist: true });
  } catch (error) {
    throw new Error(
      `Can't open the SQLite database at ${path}: ${error.message}. Mount the SQLite volume and ` +
        'set DATABASE_PATH to the database file (see README.md).',
      { cause: error },
    );
  }
  db.pragma('journal_mode = WAL'); // the peakimages/sqlite default; set again for local files
  db.pragma('busy_timeout = 5000'); // wait instead of failing while a backup or health check reads
  db.pragma('synchronous = NORMAL'); // safe with WAL, much faster than FULL
  db.pragma('foreign_keys = ON'); // off by default in SQLite; needed for ON DELETE CASCADE
  return db;
}
