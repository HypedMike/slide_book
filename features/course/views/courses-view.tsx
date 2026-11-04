import { connection } from "next/server";
import { Dialog } from "@/shared/components/dialog";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { createCourse } from "../actions/course-actions";
import { CourseCard } from "../components/course-card";
import { listCourses } from "../lib/repository";

export async function CoursesView() {
  await connection();
  const courses = listCourses();
  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-6 py-10">
      <h1 className="text-2xl font-semibold">Courses</h1>
      <Dialog trigger="New course">
        <TitleDescriptionForm action={createCourse} submitLabel="Create course" />
      </Dialog>
      {courses.length === 0 ? (
        <p className="text-zinc-500">No courses yet.</p>
      ) : (
        <div className="grid gap-3 sm:grid-cols-2">
          {courses.map((c) => (
            <CourseCard key={c.id} course={c} />
          ))}
        </div>
      )}
    </main>
  );
}
