export interface AiLogEntry {
  id: number;
  /** ISO timestamp (UTC). */
  createdAt: string;
  /** What the call was for, e.g. "Generate flashcards". */
  operation: string;
  /** Extra context, e.g. the lesson title. */
  detail: string;
  provider: string;
  model: string;
  /** null when the provider did not report usage. */
  inputTokens: number | null;
  outputTokens: number | null;
  durationMs: number;
  /** Error message; empty when the call succeeded. */
  error: string;
  status: AiCallStatus;
  /** Groups the calls of one user action (e.g. one lesson generation); empty if not grouped. */
  runId: string;
}

export type AiCallStatus = "running" | "done" | "error";

/** What the lesson page polls while a generation is running. */
export interface AiRunProgress {
  entries: AiLogEntry[];
  /** True while at least one call is still running. */
  running: boolean;
}

export type NewAiLogEntry = Pick<AiLogEntry, "operation" | "detail" | "provider" | "model" | "runId">;

export type FinishAiLogEntry = Pick<AiLogEntry, "model" | "inputTokens" | "outputTokens" | "durationMs" | "error">;

export interface AiLogTotals {
  calls: number;
  inputTokens: number;
  outputTokens: number;
}
