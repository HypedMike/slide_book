import Link from "next/link";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { buttonClass } from "@/shared/lib/styles";
import { Dialog } from "@/shared/components/dialog";
import { DeleteButton } from "@/shared/components/delete-button";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { deleteCourse, updateCourse } from "../actions/course-actions";
import { createLesson } from "../actions/lesson-actions";
import { AddTile } from "../components/add-tile";
import { LessonListItem } from "../components/lesson-list-item";
import { plural } from "../lib/format";
import { getCourse, listLessonSummaries } from "../lib/repository";

export async function CourseView({ params }: { params: Promise<{ courseId: string }> }) {
  const { courseId } = await params;
  await connection();
  const course = getCourse(courseId);
  if (!course) notFound();
  const lessons = listLessonSummaries(courseId);
  const sum = (f: (l: (typeof lessons)[number]) => number) => lessons.reduce((n, l) => n + f(l), 0);

  return (
    <main className="mx-auto flex w-full max-w-[1200px] flex-col gap-9 px-6 pb-20 pt-8">
      <Link
        href="/"
        className="inline-flex items-center gap-1.5 self-start text-sm text-muted no-underline hover:text-fg"
      >
        <svg
          aria-hidden="true"
          width="16"
          height="16"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
        >
          <path d="m15 18-6-6 6-6" />
        </svg>
        All courses
      </Link>

      <section className="flex flex-wrap items-end justify-between gap-6">
        <div className="flex min-w-0 items-center gap-5">
          <div
            aria-hidden="true"
            className="flex size-16 shrink-0 items-center justify-center rounded-[14px] bg-primary-soft font-mono text-3xl font-medium text-primary"
          >
            {course.title.trim().charAt(0).toUpperCase()}
          </div>
          <div className="flex min-w-0 flex-col gap-1">
            <h1 className="font-display text-[40px] font-semibold leading-[1.1] tracking-tight">{course.title}</h1>
            <p className="text-muted">
              {plural(lessons.length, "lesson")} ·{" "}
              {plural(
                sum((l) => l.resourceCount),
                "resource",
              )}{" "}
              ·{" "}
              {plural(
                sum((l) => l.progress.flashcardsTotal),
                "flashcard",
              )}{" "}
              ·{" "}
              {plural(
                sum((l) => l.progress.exercisesTotal),
                "exercise",
              )}
            </p>
            {course.description && <p className="text-muted">{course.description}</p>}
          </div>
        </div>
        <div className="flex flex-wrap gap-2.5">
          <Dialog trigger="Edit course">
            <TitleDescriptionForm
              action={updateCourse.bind(null, courseId)}
              submitLabel="Save"
              defaultTitle={course.title}
              defaultDescription={course.description}
            />
          </Dialog>
          <Link href={`/courses/${courseId}/settings`} className={buttonClass("secondary")}>
            Course settings
          </Link>
          <DeleteButton
            action={deleteCourse.bind(null, courseId)}
            label="Delete course"
            confirmMessage={`Delete "${course.title}" with all its lessons and resources?`}
          />
        </div>
      </section>

      <section className="flex flex-col gap-4">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <h2 className="font-display text-2xl font-semibold">Lessons</h2>
          <Dialog trigger="New lesson">
            <TitleDescriptionForm action={createLesson.bind(null, courseId)} submitLabel="Create lesson" />
          </Dialog>
        </div>
        <ol className="flex flex-col gap-3">
          {lessons.map((l, i) => (
            <LessonListItem key={l.id} lesson={l} number={i + 1} />
          ))}
          <li>
            <AddTile
              title={lessons.length === 0 ? "Add the first lesson" : "Add the next lesson"}
              description="Upload slides or a transcript to generate its study material."
              className="w-full"
            >
              <TitleDescriptionForm action={createLesson.bind(null, courseId)} submitLabel="Create lesson" />
            </AddTile>
          </li>
        </ol>
      </section>
    </main>
  );
}
