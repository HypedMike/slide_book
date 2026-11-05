import "server-only";
import { finishAiLogEntry, startAiLogEntry } from "./repository";
import type { FinishAiLogEntry, NewAiLogEntry } from "../types";

/**
 * Logs the start of an AI call and returns a function that records its outcome.
 * Logging must never break the AI call it describes, so failures are only reported to the console.
 */
export function startAiCall(entry: NewAiLogEntry): (outcome: FinishAiLogEntry) => void {
  let id: number | undefined;
  try {
    id = startAiLogEntry(entry);
  } catch (err) {
    console.error("Failed to write AI log entry", err);
  }
  return (outcome) => {
    if (id === undefined) return;
    try {
      finishAiLogEntry(id, outcome);
    } catch (err) {
      console.error("Failed to update AI log entry", err);
    }
  };
}
