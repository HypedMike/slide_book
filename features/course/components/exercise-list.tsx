import Link from "next/link";
import { buttonClass } from "@/shared/lib/styles";
import type { Exercise } from "../types";

const badge = "shrink-0 rounded-full px-2.5 py-0.5 text-xs font-medium";

export function ExerciseList({ exercises, practiceHref }: { exercises: Exercise[]; practiceHref: string }) {
  if (exercises.length === 0) {
    return <p className="rounded-2xl border border-dashed border-line-strong p-7 text-muted">No exercises yet.</p>;
  }
  const done = exercises.filter((e) => e.completed).length;
  const next = exercises.findIndex((e) => !e.completed);
  return (
    <section className="flex flex-col gap-3">
      <div className="flex flex-wrap items-center justify-between gap-4 pb-2">
        <p className="text-muted">
          {done} of {exercises.length} completed
        </p>
        <Link
          href={next >= 0 ? `${practiceHref}?n=${next + 1}` : practiceHref}
          className={buttonClass("primary", "lg")}
        >
          {next >= 0 ? `Continue exercise ${next + 1}` : "Practice again"}
        </Link>
      </div>
      <ol className="flex flex-col gap-2.5">
        {exercises.map((e, i) => (
          <li key={e.id}>
            <Link
              href={`${practiceHref}?n=${i + 1}`}
              className="flex items-start gap-4 rounded-xl border border-line-soft bg-surface px-5 py-4 text-fg no-underline hover:border-line-strong"
            >
              <span className="w-6 pt-0.5 font-mono text-[13px] text-muted">{String(i + 1).padStart(2, "0")}</span>
              <span className="line-clamp-3 min-w-0 flex-1 whitespace-pre-wrap text-pretty text-sm text-soft">
                {e.question}
              </span>
              {e.completed ? (
                <span className={`${badge} bg-link-soft text-link`}>Done</span>
              ) : i === next ? (
                <span className={`${badge} bg-primary-soft text-primary`}>Up next</span>
              ) : (
                <span className={`${badge} bg-raised text-muted`}>Not started</span>
              )}
            </Link>
          </li>
        ))}
      </ol>
    </section>
  );
}
