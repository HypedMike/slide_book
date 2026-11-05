import type { AiLogEntry } from "../types";

const fmt = new Intl.NumberFormat("en-US");

function tokens(n: number | null): string {
  return n === null ? "–" : fmt.format(n);
}

function when(iso: string): string {
  return new Date(iso).toLocaleString("en-GB", { dateStyle: "medium", timeStyle: "medium" });
}

export function AiLogTable({ entries }: { entries: AiLogEntry[] }) {
  return (
    <div className="overflow-x-auto rounded-2xl border border-line bg-surface">
      <table className="w-full text-left text-sm">
        <thead className="border-b border-line text-muted">
          <tr>
            <th className="px-4 py-3 font-medium">Time</th>
            <th className="px-4 py-3 font-medium">Operation</th>
            <th className="px-4 py-3 font-medium">Model</th>
            <th className="px-4 py-3 text-right font-medium">Input</th>
            <th className="px-4 py-3 text-right font-medium">Output</th>
            <th className="px-4 py-3 text-right font-medium">Time taken</th>
          </tr>
        </thead>
        <tbody>
          {entries.map((e) => (
            <tr key={e.id} className="border-b border-line last:border-0 align-top">
              <td className="whitespace-nowrap px-4 py-3 text-muted">{when(e.createdAt)}</td>
              <td className="px-4 py-3">
                <div className="font-medium">{e.operation}</div>
                {e.detail && <div className="text-muted">{e.detail}</div>}
                {e.error && <div className="mt-1 text-xs text-red-300">Failed: {e.error}</div>}
              </td>
              <td className="px-4 py-3 text-muted">
                {e.model || "default"}
                <div className="text-xs">{e.provider}</div>
              </td>
              <td className="px-4 py-3 text-right tabular-nums">
                {e.status === "running" ? "…" : tokens(e.inputTokens)}
              </td>
              <td className="px-4 py-3 text-right tabular-nums">
                {e.status === "running" ? "…" : tokens(e.outputTokens)}
              </td>
              <td className="whitespace-nowrap px-4 py-3 text-right tabular-nums text-muted">
                {e.status === "running" ? "Running…" : `${(e.durationMs / 1000).toFixed(1)}s`}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
