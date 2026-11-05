import Link from "next/link";
import { connection } from "next/server";
import { Button } from "@/shared/components/button";
import { clearAiLogAction } from "../actions/clear-ai-log";
import { AiLogTable } from "../components/ai-log-table";
import { getAiLogTotals, listAiLog } from "../lib/repository";

const fmt = new Intl.NumberFormat("en-US");

export async function AiLogView() {
  await connection();
  const entries = listAiLog();
  const totals = getAiLogTotals();

  return (
    <main className="mx-auto flex w-full max-w-[1000px] flex-col gap-6 px-6 pb-20 pt-12">
      <Link href="/settings" className="text-sm text-muted no-underline hover:text-fg">
        ← Settings
      </Link>
      <div className="flex items-end justify-between gap-4">
        <h1 className="font-display text-[40px] font-semibold leading-[1.1] tracking-tight">AI logs</h1>
        {entries.length > 0 && (
          <form action={clearAiLogAction}>
            <Button type="submit" variant="danger" size="sm">
              Clear log
            </Button>
          </form>
        )}
      </div>

      <dl className="grid grid-cols-3 gap-3">
        {[
          ["Calls", totals.calls],
          ["Input tokens", totals.inputTokens],
          ["Output tokens", totals.outputTokens],
        ].map(([label, value]) => (
          <div key={label} className="rounded-2xl border border-line bg-surface p-5">
            <dt className="text-sm text-muted">{label}</dt>
            <dd className="font-display text-2xl font-semibold">{fmt.format(Number(value))}</dd>
          </div>
        ))}
      </dl>

      {entries.length === 0 ? (
        <p className="rounded-2xl border border-line bg-surface p-7 text-sm text-muted">
          No AI calls yet. Generating study material or checking an answer will show up here.
        </p>
      ) : (
        <AiLogTable entries={entries} />
      )}
    </main>
  );
}
