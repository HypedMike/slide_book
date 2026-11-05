import Link from "next/link";
import { ProgressBar } from "@/shared/components/progress-bar";
import { buttonClass } from "@/shared/lib/styles";
import { plural } from "../lib/format";
import type { ContinueTarget } from "../types";

export function ContinueCard({ target }: { target: ContinueTarget }) {
  const { course, lesson, resources, progress, nextExercise } = target;
  const base = `/courses/${course.id}/lessons/${lesson.id}`;

  return (
    <div className="flex flex-wrap overflow-hidden rounded-2xl border border-line bg-surface">
      <div className="flex min-w-0 flex-[999_1_520px] flex-col gap-6 p-8">
        <div className="flex flex-col gap-2">
          <p className="text-sm text-muted">{course.title}</p>
          <h2 className="font-display text-3xl font-semibold tracking-tight">{lesson.title}</h2>
          <p className="max-w-[560px] text-pretty text-muted">
            {lesson.description ? `${lesson.description} ` : ""}
            Built from {plural(resources.length, "resource")}.
          </p>
        </div>
        <div className="grid gap-4 [grid-template-columns:repeat(auto-fit,minmax(min(200px,100%),1fr))]">
          <div className="flex flex-col gap-2">
            <div className="flex justify-between text-sm">
              <span>Flashcards reviewed</span>
              <span className="font-mono text-muted">
                {progress.flashcardsReviewed} / {progress.flashcardsTotal}
              </span>
            </div>
            <ProgressBar
              value={progress.flashcardsReviewed}
              max={progress.flashcardsTotal}
              label="Flashcards reviewed"
            />
          </div>
          <div className="flex flex-col gap-2">
            <div className="flex justify-between text-sm">
              <span>Exercises completed</span>
              <span className="font-mono text-muted">
                {progress.exercisesCompleted} / {progress.exercisesTotal}
              </span>
            </div>
            <ProgressBar
              value={progress.exercisesCompleted}
              max={progress.exercisesTotal}
              label="Exercises completed"
              tone="link"
            />
          </div>
        </div>
        <div className="flex flex-wrap gap-3">
          {nextExercise !== null && (
            <Link href={`${base}/exercises?n=${nextExercise}`} className={buttonClass("primary", "lg")}>
              Continue exercise {nextExercise}
              <svg
                aria-hidden="true"
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M5 12h14" />
                <path d="m13 6 6 6-6 6" />
              </svg>
            </Link>
          )}
          {progress.flashcardsDue > 0 && (
            <Link
              href={`${base}/flashcards`}
              className={buttonClass(nextExercise === null ? "primary" : "secondary", "lg")}
            >
              Review {plural(progress.flashcardsDue, "flashcard")}
            </Link>
          )}
          <Link href={base} className={buttonClass("ghost", "lg")}>
            Open lesson
          </Link>
        </div>
      </div>
      <aside className="flex min-w-0 flex-[1_1_300px] flex-col gap-4 border-l border-line-soft bg-sunken p-8">
        <h3 className="text-[13px] font-semibold uppercase tracking-wider text-muted">Built from</h3>
        {resources.length === 0 ? (
          <p className="text-sm text-muted">No resources yet.</p>
        ) : (
          <ul className="flex flex-col gap-2.5">
            {resources.map((r) => (
              <li key={r.id} className="flex items-center gap-3 rounded-[10px] border border-line-soft bg-surface p-3">
                <span className="rounded-[5px] bg-line px-1.5 py-0.5 font-mono text-[11px] font-medium uppercase">
                  {r.kind === "transcript" ? "TXT" : r.kind}
                </span>
                <span className="min-w-0 flex-1 truncate text-sm">{r.title}</span>
              </li>
            ))}
          </ul>
        )}
        <p className="text-[13px] text-muted">
          Explanations, flashcards and exercises are regenerated when you ask for it from the lesson page.
        </p>
      </aside>
    </div>
  );
}
