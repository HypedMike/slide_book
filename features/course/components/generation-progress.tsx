"use client";

import { useEffect, useState } from "react";
import type { AiLogEntry, AiRunProgress } from "@/features/ai-log";

const fmt = new Intl.NumberFormat("en-US");

function useRunProgress(runId: string, active: boolean): AiLogEntry[] {
  const [entries, setEntries] = useState<AiLogEntry[]>([]);

  useEffect(() => {
    if (!runId) return;
    let stopped = false;
    const poll = async () => {
      try {
        const res = await fetch(`/api/ai-progress?runId=${encodeURIComponent(runId)}`, { cache: "no-store" });
        if (res.ok && !stopped) setEntries(((await res.json()) as AiRunProgress).entries);
      } catch {
        // Transient network error: the next tick retries.
      }
    };
    void poll();
    // While generating, refresh every second; one last poll after it ends picks up final tokens.
    if (!active)
      return () => {
        stopped = true;
      };
    const timer = setInterval(poll, 1000);
    return () => {
      stopped = true;
      clearInterval(timer);
    };
  }, [runId, active]);

  return entries;
}

function Status({ entry }: { entry: AiLogEntry }) {
  if (entry.status === "running") {
    return <span className="animate-pulse text-primary">Running…</span>;
  }
  if (entry.status === "error") return <span className="text-red-300">Failed</span>;
  return <span className="text-muted">Done in {(entry.durationMs / 1000).toFixed(1)}s</span>;
}

/** Live per-call status and token usage for one generation run. */
export function GenerationProgress({ runId, active }: { runId: string; active: boolean }) {
  const entries = useRunProgress(runId, active);
  if (entries.length === 0) return null;

  const input = entries.reduce((n, e) => n + (e.inputTokens ?? 0), 0);
  const output = entries.reduce((n, e) => n + (e.outputTokens ?? 0), 0);

  return (
    <div aria-live="polite" className="w-72 rounded-xl border border-line bg-surface p-3 text-sm">
      <ul className="flex flex-col gap-1.5">
        {entries.map((e) => (
          <li key={e.id} className="flex flex-col">
            <div className="flex items-center justify-between gap-3">
              <span className="font-medium">{e.operation.replace(/^Generate /, "")}</span>
              <Status entry={e} />
            </div>
            {e.status !== "running" && e.inputTokens !== null && (
              <span className="text-xs tabular-nums text-muted">
                {fmt.format(e.inputTokens)} in · {fmt.format(e.outputTokens ?? 0)} out
              </span>
            )}
          </li>
        ))}
      </ul>
      <p className="mt-2 border-t border-line pt-2 text-xs tabular-nums text-muted">
        Total: {fmt.format(input)} in · {fmt.format(output)} out tokens
      </p>
    </div>
  );
}
