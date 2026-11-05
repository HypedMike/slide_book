import Link from "next/link";
import { buttonClass } from "@/shared/lib/styles";
import { InteractivePage } from "./interactive-page";

export function ExplanationPanel({
  html,
  practiceHref,
  hasExercises,
}: {
  html: string;
  practiceHref: string;
  hasExercises: boolean;
}) {
  if (!html) {
    return (
      <section className="flex flex-col gap-2 rounded-2xl border border-dashed border-line-strong p-7 text-muted">
        <h2 className="font-display text-lg font-semibold text-fg">No explanation yet</h2>
        <p>
          Add your resources, then generate study material to get an interactive explanation, flashcards and exercises.
        </p>
      </section>
    );
  }
  return (
    <article className="flex flex-col gap-6 rounded-2xl border border-line bg-surface p-6">
      <p className="text-sm text-muted">AI explanation · interactive</p>
      <InteractivePage html={html} title="Lesson explanation" />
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
