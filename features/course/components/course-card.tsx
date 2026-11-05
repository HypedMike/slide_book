import Link from "next/link";
import { ProgressBar } from "@/shared/components/progress-bar";
import { overallProgress, plural, studiedLabel } from "../lib/format";
import type { CourseSummary } from "../types";

export function CourseCard({ course }: { course: CourseSummary }) {
  const { progress } = course;
  const overall = overallProgress(progress);
  return (
    <Link
      href={`/courses/${course.id}`}
      className="flex flex-col gap-5 rounded-[14px] border border-line bg-surface p-6 text-fg no-underline hover:border-line-strong"
    >
      <div className="flex items-start justify-between gap-3">
        <div
          aria-hidden="true"
          className="flex size-11 items-center justify-center rounded-[10px] bg-primary-soft font-mono text-xl font-medium text-primary"
        >
          {course.title.trim().charAt(0).toUpperCase()}
        </div>
        <span className="text-[13px] text-muted">{studiedLabel(course.lastStudiedAt)}</span>
      </div>
      <div className="flex flex-col gap-1">
        <h3 className="font-display text-xl font-semibold">{course.title}</h3>
        <p className="text-sm text-muted">
          {plural(course.lessonCount, "lesson")} · {plural(course.resourceCount, "resource")}
        </p>
        {course.description && <p className="line-clamp-2 text-sm text-muted">{course.description}</p>}
      </div>
      <div className="flex flex-wrap gap-2 text-[13px]">
        <span className="rounded-full bg-raised px-2.5 py-1 text-soft">
          {plural(progress.flashcardsTotal, "flashcard")}
        </span>
        <span className="rounded-full bg-raised px-2.5 py-1 text-soft">
          {plural(progress.exercisesTotal, "exercise")}
        </span>
      </div>
      <ProgressBar value={overall.value} max={overall.max} label={`${course.title} progress`} size="xs" />
    </Link>
  );
}
