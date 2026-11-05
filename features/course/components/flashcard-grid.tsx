import Link from "next/link";
import { buttonClass } from "@/shared/lib/styles";
import { plural } from "../lib/format";
import type { Flashcard, FlashcardStatus, Progress } from "../types";

const STATUS: Record<FlashcardStatus, { label: string; dot: string }> = {
  known: { label: "Known", dot: "bg-link" },
  learning: { label: "Learning", dot: "bg-primary" },
  new: { label: "New", dot: "border-[1.5px] border-[#7d8493]" },
};

export function FlashcardGrid({
  flashcards,
  progress,
  reviewHref,
}: {
  flashcards: Flashcard[];
  progress: Progress;
  reviewHref: string;
}) {
  if (flashcards.length === 0) {
    return <p className="rounded-2xl border border-dashed border-line-strong p-7 text-muted">No flashcards yet.</p>;
  }
  const count = (s: FlashcardStatus) => flashcards.filter((f) => f.status === s).length;
  const due = progress.flashcardsDue;
  return (
    <section className="flex flex-col gap-5">
      <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-line bg-surface p-6">
        <div className="flex flex-col gap-1">
          <h2 className="font-display text-[22px] font-semibold">
            {due > 0 ? `${plural(due, "card")} to review` : "All caught up"}
          </h2>
          <p className="text-sm text-muted">
            {count("known")} known · {count("learning")} learning · {count("new")} new
          </p>
        </div>
        {due > 0 && (
          <Link href={reviewHref} className={buttonClass("primary", "lg")}>
            Start review
          </Link>
        )}
      </div>
      <ul className="grid gap-2.5 [grid-template-columns:repeat(auto-fill,minmax(min(260px,100%),1fr))]">
        {flashcards.map((f) => (
          <li
            key={f.id}
            className="flex items-center gap-3 rounded-xl border border-line-soft bg-surface px-4 py-3.5 text-sm"
          >
            <span aria-hidden="true" className={`size-2 shrink-0 rounded-full ${STATUS[f.status].dot}`} />
            <span className="min-w-0 flex-1">{f.front}</span>
            <span className="text-xs text-muted">{STATUS[f.status].label}</span>
          </li>
        ))}
      </ul>
    </section>
  );
}
