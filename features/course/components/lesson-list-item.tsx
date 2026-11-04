import Link from "next/link";
import { DeleteButton } from "@/shared/components/delete-button";
import { deleteLesson } from "../actions/lesson-actions";
import type { Lesson } from "../types";

export function LessonListItem({ lesson }: { lesson: Lesson }) {
  return (
    <li className="flex items-center justify-between gap-4 rounded-lg border border-zinc-200 p-4 dark:border-zinc-800">
      <Link href={`/courses/${lesson.courseId}/lessons/${lesson.id}`} className="min-w-0 flex-1">
        <h3 className="font-medium">{lesson.title}</h3>
        {lesson.description && (
          <p className="truncate text-sm text-zinc-600 dark:text-zinc-400">{lesson.description}</p>
        )}
      </Link>
      <DeleteButton
        action={deleteLesson.bind(null, lesson.courseId, lesson.id)}
        confirmMessage={`Delete lesson "${lesson.title}" and its resources?`}
      />
    </li>
  );
}
