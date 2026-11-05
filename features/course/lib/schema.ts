import "server-only";
import type { Database } from "@/shared/db";

const SCHEMA = `
CREATE TABLE IF NOT EXISTS courses (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS lessons (
  id TEXT PRIMARY KEY,
  course_id TEXT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS resources (
  id TEXT PRIMARY KEY,
  lesson_id TEXT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  kind TEXT NOT NULL,
  title TEXT NOT NULL,
  content TEXT NOT NULL DEFAULT '',
  url TEXT NOT NULL DEFAULT '',
  file_path TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS flashcards (
  id TEXT PRIMARY KEY,
  lesson_id TEXT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  front TEXT NOT NULL,
  back TEXT NOT NULL,
  position INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS exercises (
  id TEXT PRIMARY KEY,
  lesson_id TEXT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  hint TEXT NOT NULL DEFAULT '',
  position INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS explanations (
  lesson_id TEXT PRIMARY KEY REFERENCES lessons(id) ON DELETE CASCADE,
  sections TEXT NOT NULL
);
`;

/** Columns added after the first release: [table, column, definition]. */
const COLUMNS: [string, string, string][] = [
  ["courses", "university", "TEXT NOT NULL DEFAULT ''"],
  ["courses", "course_name", "TEXT NOT NULL DEFAULT ''"],
  ["lessons", "studied_at", "TEXT"],
  ["flashcards", "source", "TEXT NOT NULL DEFAULT ''"],
  ["flashcards", "status", "TEXT NOT NULL DEFAULT 'new'"],
  ["flashcards", "due_at", "TEXT"],
  ["exercises", "source", "TEXT NOT NULL DEFAULT ''"],
  ["exercises", "visual", "TEXT NOT NULL DEFAULT ''"],
  ["exercises", "completed", "INTEGER NOT NULL DEFAULT 0"],
];

const migrated = new WeakSet<Database>();

export function ensureCourseSchema(db: Database): Database {
  if (!migrated.has(db)) {
    db.exec(SCHEMA);
    for (const [table, column, definition] of COLUMNS) {
      const exists = db.all<{ name: string }>(`PRAGMA table_info(${table})`).some((c) => c.name === column);
      if (!exists) db.exec(`ALTER TABLE ${table} ADD COLUMN ${column} ${definition}`);
    }
    migrated.add(db);
  }
  return db;
}
