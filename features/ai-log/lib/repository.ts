import "server-only";
import { getDb, type Database } from "@/shared/db";
import type { AiLogEntry, AiLogTotals, FinishAiLogEntry, NewAiLogEntry } from "../types";

const migrated = new WeakSet<Database>();

function db(): Database {
  const d = getDb();
  if (!migrated.has(d)) {
    d.exec(`CREATE TABLE IF NOT EXISTS ai_log (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
      operation TEXT NOT NULL,
      detail TEXT NOT NULL DEFAULT '',
      provider TEXT NOT NULL,
      model TEXT NOT NULL DEFAULT '',
      input_tokens INTEGER,
      output_tokens INTEGER,
      duration_ms INTEGER NOT NULL,
      error TEXT NOT NULL DEFAULT ''
    )`);
    const cols = d.all<{ name: string }>("PRAGMA table_info(ai_log)").map((c) => c.name);
    if (!cols.includes("status")) d.exec("ALTER TABLE ai_log ADD COLUMN status TEXT NOT NULL DEFAULT 'done'");
    if (!cols.includes("run_id")) d.exec("ALTER TABLE ai_log ADD COLUMN run_id TEXT NOT NULL DEFAULT ''");
    d.exec("CREATE INDEX IF NOT EXISTS ai_log_run ON ai_log (run_id)");
    // Calls left "running" by a crashed/restarted server will never finish.
    d.run(
      "UPDATE ai_log SET status = 'error', error = 'Interrupted' WHERE status = 'running' AND created_at < strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '-15 minutes')",
    );
    migrated.add(d);
  }
  return d;
}

/** Inserts a "running" entry and returns its id. */
export function startAiLogEntry(e: NewAiLogEntry): number {
  const r = db().run(
    "INSERT INTO ai_log (operation, detail, provider, model, run_id, status, duration_ms) VALUES (?, ?, ?, ?, ?, 'running', 0)",
    [e.operation, e.detail, e.provider, e.model, e.runId],
  );
  return Number(r.lastInsertId);
}

export function finishAiLogEntry(id: number, e: FinishAiLogEntry): void {
  db().run(
    "UPDATE ai_log SET status = ?, model = ?, input_tokens = ?, output_tokens = ?, duration_ms = ?, error = ? WHERE id = ?",
    [e.error ? "error" : "done", e.model, e.inputTokens, e.outputTokens, e.durationMs, e.error, id],
  );
}

interface Row {
  id: number;
  created_at: string;
  operation: string;
  detail: string;
  provider: string;
  model: string;
  input_tokens: number | null;
  output_tokens: number | null;
  duration_ms: number;
  error: string;
  status: AiLogEntry["status"];
  run_id: string;
}

function toEntry(r: Row): AiLogEntry {
  return {
    id: r.id,
    createdAt: r.created_at,
    operation: r.operation,
    detail: r.detail,
    provider: r.provider,
    model: r.model,
    inputTokens: r.input_tokens,
    outputTokens: r.output_tokens,
    durationMs: r.duration_ms,
    error: r.error,
    status: r.status,
    runId: r.run_id,
  };
}

export function listAiLog(limit = 200): AiLogEntry[] {
  return db().all<Row>("SELECT * FROM ai_log ORDER BY id DESC LIMIT ?", [limit]).map(toEntry);
}

export function listAiRun(runId: string): AiLogEntry[] {
  return db().all<Row>("SELECT * FROM ai_log WHERE run_id = ? ORDER BY id", [runId]).map(toEntry);
}

export function getAiLogTotals(): AiLogTotals {
  const r = db().get<{ calls: number; i: number | null; o: number | null }>(
    "SELECT COUNT(*) AS calls, SUM(input_tokens) AS i, SUM(output_tokens) AS o FROM ai_log",
  );
  return { calls: r?.calls ?? 0, inputTokens: r?.i ?? 0, outputTokens: r?.o ?? 0 };
}

export function clearAiLog(): void {
  db().run("DELETE FROM ai_log");
}
