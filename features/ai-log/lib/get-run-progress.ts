import "server-only";
import { listAiRun } from "./repository";
import type { AiRunProgress } from "../types";

/** Live status of every AI call recorded under `runId`. */
export function getRunProgress(runId: string): AiRunProgress {
  const entries = runId ? listAiRun(runId) : [];
  return { entries, running: entries.some((e) => e.status === "running") };
}
