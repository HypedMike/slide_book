import "server-only";
import { join } from "node:path";
import { SqliteDatabase } from "./sqlite-database";
import type { Database } from "./types";

export type { Database, RunResult, SqlParams, SqlValue } from "./types";

type DbFactory = () => Database;

/** Register new implementations here and select them with DB_PROVIDER. */
const providers: Record<string, DbFactory> = {
  sqlite: () =>
    new SqliteDatabase(
      process.env.DATABASE_PATH ?? join(/* turbopackIgnore: true */ process.cwd(), "data", "slide_book.db"),
    ),
};

const globalForDb = globalThis as unknown as { __db?: Database };

/** Singleton database chosen by `DB_PROVIDER` (default: "sqlite"). Survives dev hot reloads. */
export function getDb(): Database {
  if (globalForDb.__db) return globalForDb.__db;
  const name = process.env.DB_PROVIDER ?? "sqlite";
  const factory = providers[name];
  if (!factory) {
    throw new Error(
      `Unknown DB_PROVIDER "${name}". Available: ${Object.keys(providers).join(", ")}`,
    );
  }
  return (globalForDb.__db = factory());
}
