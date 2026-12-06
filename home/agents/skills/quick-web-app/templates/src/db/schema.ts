// App tables go here. Auth tables (user, session, account, verification) are generated
// into ./auth-schema.ts by `pnpm dlx auth@<better-auth version> generate` and re-exported below.
export * from './auth-schema';

// SQLite has no boolean, date or uuid types: booleans are 0/1 integers (`mode: 'boolean'`),
// calendar dates are `YYYY-MM-DD` text, timestamps are Unix seconds (`mode: 'timestamp'`), and
// ids are UUID text. Give ids a SQL default so rows inserted from the sqlite3 shell get one too.
// Example (snake_case keys keep SQL and TS names identical):
//
// import { sql } from 'drizzle-orm';
// import { integer, sqliteTable, text } from 'drizzle-orm/sqlite-core';
//
// const uuidV4 = sql`(lower(hex(randomblob(4))) || '-' || lower(hex(randomblob(2))) || '-4' ||
//   substr(lower(hex(randomblob(2))), 2) || '-' || substr('89ab', 1 + (abs(random()) % 4), 1) ||
//   substr(lower(hex(randomblob(2))), 2) || '-' || lower(hex(randomblob(6))))`;
//
// export const items = sqliteTable('items', {
//   id: text('id').primaryKey().default(uuidV4),
//   name: text('name').notNull(),
//   done: integer('done', { mode: 'boolean' }).notNull().default(false),
//   created_at: integer('created_at', { mode: 'timestamp' }).notNull().default(sql`(unixepoch())`),
// });
