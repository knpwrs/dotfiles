// Test helper: run SQL against the app's SQLite database from an e2e script on the host.
//
// The database file lives in a Docker volume, so the host can't open it safely (WAL needs the
// same kernel for its shared-memory file). Instead this keeps one Node process running inside a
// container that mounts the volume (the dev `app` service, or `prod`), opens the file with the
// app's own scripts/sqlite.mjs, and answers JSON-line queries over stdin/stdout.
//
//   import { connectSql } from './sql-client.mjs'
//   const db = await connectSql({ project: '/path/to/app' })           // service defaults to 'app'
//   const rows = await db.query('SELECT * FROM items WHERE id = ?', [id])
//   await db.close()
//
// Booleans come back as 0/1 and timestamps as numbers, exactly as SQLite stores them. Pass
// booleans as 1/0 too. `query` runs any statement; it returns rows for SELECT and RETURNING.
import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';

const SERVER = `
import { createInterface } from 'node:readline';
const { openDatabase } = await import('/app/scripts/sqlite.mjs');
const db = openDatabase();
for await (const line of createInterface({ input: process.stdin })) {
  const { id, sql, params } = JSON.parse(line);
  try {
    const stmt = db.prepare(sql);
    const rows = stmt.reader ? stmt.all(...params) : (stmt.run(...params), []);
    process.stdout.write(JSON.stringify({ id, rows }) + '\\n');
  } catch (e) {
    process.stdout.write(JSON.stringify({ id, error: e.message, code: e.code }) + '\\n');
  }
}
`;

export async function connectSql({ project = process.cwd(), service = 'app' } = {}) {
  const proc = spawn(
    'docker',
    ['compose', 'exec', '-T', service, 'node', '--input-type=module', '-e', SERVER],
    { cwd: project, stdio: ['pipe', 'pipe', 'inherit'] },
  );
  const pending = new Map();
  let next = 1;
  createInterface({ input: proc.stdout }).on('line', (line) => {
    const msg = JSON.parse(line);
    const p = pending.get(msg.id);
    pending.delete(msg.id);
    if (msg.error) p.reject(Object.assign(new Error(msg.error), { code: msg.code }));
    else p.resolve(msg.rows);
  });
  const query = (sql, params = []) =>
    new Promise((resolve, reject) => {
      const id = next++;
      pending.set(id, { resolve, reject });
      proc.stdin.write(JSON.stringify({ id, sql, params }) + '\n');
    });
  await query('SELECT 1');
  return {
    query,
    close: () =>
      new Promise((resolve) => {
        proc.on('exit', resolve);
        proc.stdin.end();
      }),
  };
}
