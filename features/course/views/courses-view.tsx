import { connection } from "next/server";
import { Dialog } from "@/shared/components/dialog";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { createCourse } from "../actions/course-actions";
import { AddTile } from "../components/add-tile";
import { ContinueCard } from "../components/continue-card";
import { CourseCard } from "../components/course-card";
import { getContinueTarget, listCourses } from "../lib/repository";

export async function CoursesView() {
  await connection();
  const courses = listCourses();
  const target = getContinueTarget();
  const today = new Date().toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" });

  return (
    <main className="mx-auto flex w-full max-w-[1200px] flex-col gap-12 px-6 pb-20 pt-12">
      <section className="flex flex-col gap-5">
        <div className="flex flex-col gap-1.5">
          <p className="text-sm text-muted">{today}</p>
          <h1 className="font-display text-[40px] font-semibold leading-[1.1] tracking-tight">
            {target ? "Pick up where you left off" : "Your study workspace"}
          </h1>
        </div>
        {target && <ContinueCard target={target} />}
      </section>

      <section className="flex flex-col gap-5">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <h2 className="font-display text-2xl font-semibold">Courses</h2>
          <Dialog trigger="New course">
            <TitleDescriptionForm action={createCourse} submitLabel="Create course" />
          </Dialog>
        </div>
        <div className="grid gap-4 [grid-template-columns:repeat(auto-fill,minmax(min(340px,100%),1fr))]">
          {courses.map((c) => (
            <CourseCard key={c.id} course={c} />
          ))}
          <AddTile
            title="Add a course"
            description="Drop in slides, transcripts or notes. Slide Book turns them into explanations, flashcards and exercises."
            className="min-h-[220px]"
          >
            <TitleDescriptionForm action={createCourse} submitLabel="Create course" />
          </AddTile>
        </div>
      </section>
    </main>
  );
}
