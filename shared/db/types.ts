export type SqlValue = string | number | bigint | null | Uint8Array;
export type SqlParams = SqlValue[];

export interface RunResult {
  changes: number;
  lastInsertId: number | bigint;
}

/** Database-agnostic interface. Features depend on this, never on a driver. */
export interface Database {
  /** Execute a statement that returns no rows (INSERT/UPDATE/DELETE/DDL). */
  run(sql: string, params?: SqlParams): RunResult;
  /** Return the first matching row, or undefined. */
  get<T = Record<string, SqlValue>>(sql: string, params?: SqlParams): T | undefined;
  /** Return all matching rows. */
  all<T = Record<string, SqlValue>>(sql: string, params?: SqlParams): T[];
  /** Execute raw SQL (multiple statements, e.g. migrations). */
  exec(sql: string): void;
  /** Run `fn` atomically; rolls back if it throws. Nested calls join the outer transaction. */
  transaction<T>(fn: () => T): T;
  close(): void;
}
