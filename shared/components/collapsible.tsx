import type { ReactNode } from "react";

export function Collapsible({ summary, children }: { summary: string; children: ReactNode }) {
  return (
    <details className="rounded-md border border-zinc-200 p-3 dark:border-zinc-800">
      <summary className="cursor-pointer text-sm font-medium">{summary}</summary>
      <div className="mt-3">{children}</div>
    </details>
  );
}
