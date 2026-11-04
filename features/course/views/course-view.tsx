import Link from "next/link";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { Collapsible } from "@/shared/components/collapsible";
import { DeleteButton } from "@/shared/components/delete-button";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { deleteCourse, updateCourse } from "../actions/course-actions";
import { createLesson } from "../actions/lesson-actions";
import { LessonListItem } from "../components/lesson-list-item";
import { getCourse, listLessons } from "../lib/repository";

export async function CourseView({ params }: { params: Promise<{ courseId: string }> }) {
  const { courseId } = await params;
  await connection();
  const course = getCourse(courseId);
  if (!course) notFound();
  const lessons = listLessons(courseId);

  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-6 py-10">
      <Link href="/" className="text-sm text-zinc-500 hover:underline">← Courses</Link>
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold">{course.title}</h1>
          {course.description && <p className="mt-1 text-zinc-600 dark:text-zinc-400">{course.description}</p>}
        </div>
        <DeleteButton
          action={deleteCourse.bind(null, courseId)}
          label="Delete course"
          confirmMessage={`Delete "${course.title}" with all its lessons and resources?`}
        />
      </div>
      <Collapsible summary="Edit course">
        <TitleDescriptionForm
          action={updateCourse.bind(null, courseId)}
          submitLabel="Save"
          defaultTitle={course.title}
          defaultDescription={course.description}
        />
      </Collapsible>

      <h2 className="text-lg font-semibold">Lessons</h2>
      <Collapsible summary="New lesson">
        <TitleDescriptionForm action={createLesson.bind(null, courseId)} submitLabel="Create lesson" />
      </Collapsible>
      {lessons.length === 0 ? (
        <p className="text-zinc-500">No lessons yet.</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {lessons.map((l) => (
            <LessonListItem key={l.id} lesson={l} />
          ))}
        </ul>
      )}
    </main>
  );
}
