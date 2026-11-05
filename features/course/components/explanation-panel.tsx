import Link from "next/link";
import { buttonClass } from "@/shared/lib/styles";
import { plural } from "../lib/format";
import type { ExplanationSection } from "../types";
import { SourceChip } from "./source-chip";

export function ExplanationPanel({
  sections,
  practiceHref,
  hasExercises,
}: {
  sections: ExplanationSection[];
  practiceHref: string;
  hasExercises: boolean;
}) {
  if (sections.length === 0) {
    return (
      <section className="flex flex-col gap-2 rounded-2xl border border-dashed border-line-strong p-7 text-muted">
        <h2 className="font-display text-lg font-semibold text-fg">No explanation yet</h2>
        <p>Add your resources, then generate study material to get an explanation with sources, flashcards and exercises.</p>
      </section>
    );
  }
  return (
    <article className="flex flex-col gap-8 rounded-2xl border border-line bg-surface p-9">
      <p className="text-sm text-muted">AI explanation · {plural(sections.length, "section")}</p>
      {sections.map((s, i) => (
        <section key={i} className="flex max-w-[720px] flex-col gap-3">
          <h2 className="font-display text-[22px] font-semibold">
            {i + 1} · {s.heading}
          </h2>
          {s.body.split(/\n{2,}/).map((p, j) => (
            <p key={j} className="whitespace-pre-wrap text-pretty text-soft">
              {p}
            </p>
          ))}
          {s.code && (
            <pre className="overflow-x-auto rounded-xl border border-line-soft bg-canvas px-5 py-4 font-mono text-sm leading-[1.7]">
              {s.code}
            </pre>
          )}
          {s.sources.length > 0 && (
            <p className="flex flex-wrap gap-2">
              {s.sources.map((src) => (
                <SourceChip key={src} source={src} />
              ))}
            </p>
          )}
        </section>
      ))}
      {hasExercises && (
        <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-line-soft bg-sunken p-5">
          <p className="text-soft">Ready to test yourself?</p>
          <Link href={practiceHref} className={buttonClass("primary")}>
            Practice this
          </Link>
        </div>
      )}
    </article>
  );
}
