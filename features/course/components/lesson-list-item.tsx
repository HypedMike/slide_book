import Link from "next/link";
import { ProgressBar } from "@/shared/components/progress-bar";
import { plural } from "../lib/format";
import type { LessonSummary } from "../types";

export function LessonListItem({ lesson, number }: { lesson: LessonSummary; number: number }) {
  const { progress } = lesson;
  return (
    <li>
      <Link
        href={`/courses/${lesson.courseId}/lessons/${lesson.id}`}
        className="flex flex-wrap items-center gap-6 rounded-[14px] border border-line bg-surface px-6 py-5 text-fg no-underline hover:border-line-strong"
      >
        <span className="w-7 font-mono text-sm text-muted">{String(number).padStart(2, "0")}</span>
        <div className="flex min-w-0 flex-[999_1_280px] flex-col gap-1">
          <span className="font-display text-[19px] font-semibold">{lesson.title}</span>
          <span className="truncate text-sm text-muted">
            {plural(lesson.resourceCount, "resource")}
            {lesson.description ? ` · ${lesson.description}` : ""}
          </span>
        </div>
        <div className="flex flex-[1_1_320px] flex-wrap items-center gap-6">
          <div className="flex flex-[1_1_120px] flex-col gap-1.5">
            <span className="text-[13px] text-muted">
              Flashcards{" "}
              <span className="font-mono text-fg">
                {progress.flashcardsReviewed}/{progress.flashcardsTotal}
              </span>
            </span>
            <ProgressBar
              value={progress.flashcardsReviewed}
              max={progress.flashcardsTotal}
              label="Flashcards"
              size="xs"
            />
          </div>
          <div className="flex flex-[1_1_120px] flex-col gap-1.5">
            <span className="text-[13px] text-muted">
              Exercises{" "}
              <span className="font-mono text-fg">
                {progress.exercisesCompleted}/{progress.exercisesTotal}
              </span>
            </span>
            <ProgressBar
              value={progress.exercisesCompleted}
              max={progress.exercisesTotal}
              label="Exercises"
              tone="link"
              size="xs"
            />
          </div>
          <svg
            aria-hidden="true"
            width="20"
            height="20"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="text-muted"
          >
            <path d="m9 18 6-6-6-6" />
          </svg>
        </div>
      </Link>
    </li>
  );
}
