import Link from "next/link";
import type { CourseSummary } from "../types";

export function CourseCard({ course }: { course: CourseSummary }) {
  return (
    <Link
      href={`/courses/${course.id}`}
      className="flex flex-col gap-1 rounded-lg border border-zinc-200 p-4 hover:border-zinc-400 dark:border-zinc-700 dark:hover:border-zinc-600"
    >
      <h2 className="font-semibold">{course.title}</h2>
      {course.description && <p className="line-clamp-2 text-sm text-zinc-600 dark:text-zinc-400">{course.description}</p>}
      <p className="mt-2 text-xs text-zinc-500">
        {course.lessonCount} {course.lessonCount === 1 ? "lesson" : "lessons"}
      </p>
    </Link>
  );
}
