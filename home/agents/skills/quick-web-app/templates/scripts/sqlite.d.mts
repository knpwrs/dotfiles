import type Database from 'better-sqlite3';

export const DEFAULT_DATABASE_PATH: string;
export function openDatabase(path?: string): Database.Database;
