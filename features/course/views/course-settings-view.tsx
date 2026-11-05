import Link from "next/link";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { CourseSettingsForm } from "../components/course-settings-form";
import { getCourse } from "../lib/repository";

export async function CourseSettingsView({ params }: { params: Promise<{ courseId: string }> }) {
  const { courseId } = await params;
  await connection();
  const course = getCourse(courseId);
  if (!course) notFound();

  return (
    <main className="mx-auto flex w-full max-w-[1200px] flex-col gap-8 px-6 pb-20 pt-8">
      <Link
        href={`/courses/${courseId}`}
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
        {course.title}
      </Link>
      <h1 className="font-display text-[32px] font-semibold leading-[1.1] tracking-tight">Course settings</h1>
      <CourseSettingsForm course={course} />
    </main>
  );
}
