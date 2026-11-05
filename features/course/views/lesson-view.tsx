import Link from "next/link";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { Dialog } from "@/shared/components/dialog";
import { DeleteButton } from "@/shared/components/delete-button";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { deleteLesson, updateLesson } from "../actions/lesson-actions";
import { ExerciseList } from "../components/exercise-list";
import { ExplanationPanel } from "../components/explanation-panel";
import { FlashcardGrid } from "../components/flashcard-grid";
import { GenerateButton } from "../components/generate-button";
import { LessonTabs, type LessonTab } from "../components/lesson-tabs";
import { ResourceCreateForm } from "../components/resource-create-form";
import { ResourceItem } from "../components/resource-item";
import { plural } from "../lib/format";
import {
  getCourse,
  getExplanation,
  getLesson,
  getLessonProgress,
  listExercises,
  listFlashcards,
  listLessons,
  listResources,
} from "../lib/repository";

const TABS: LessonTab[] = ["explain", "cards", "ex"];

export async function LessonView({
  params,
  searchParams,
}: {
  params: Promise<{ courseId: string; lessonId: string }>;
  searchParams: Promise<{ tab?: string }>;
}) {
  const { courseId, lessonId } = await params;
  const { tab: tabParam } = await searchParams;
  await connection();
  const course = getCourse(courseId);
  const lesson = getLesson(lessonId);
  if (!course || !lesson || lesson.courseId !== courseId) notFound();

  const tab = TABS.find((t) => t === tabParam) ?? "explain";
  const resources = listResources(lessonId);
  const flashcards = listFlashcards(lessonId);
  const exercises = listExercises(lessonId);
  const explanation = getExplanation(lessonId);
  const progress = getLessonProgress(lessonId);
  const number = listLessons(courseId).findIndex((l) => l.id === lessonId) + 1;
  const hasExisting = flashcards.length + exercises.length > 0;

  const base = `/courses/${courseId}/lessons/${lessonId}`;
  const practiceHref = `${base}/exercises`;

  return (
    <main className="mx-auto flex w-full max-w-[1280px] flex-col gap-7 px-6 pb-20 pt-8">
      <nav aria-label="Breadcrumb" className="flex flex-wrap items-center gap-2 text-sm text-muted">
        <Link href="/" className="text-muted no-underline hover:text-fg">
          Courses
        </Link>
        <span aria-hidden="true">/</span>
        <Link href={`/courses/${courseId}`} className="text-muted no-underline hover:text-fg">
          {course.title}
        </Link>
        <span aria-hidden="true">/</span>
        <span className="text-fg">{lesson.title}</span>
      </nav>

      <section className="flex flex-wrap items-end justify-between gap-5">
        <div className="flex min-w-0 flex-col gap-1.5">
          <p className="font-mono text-[13px] uppercase text-primary">Lesson {String(number).padStart(2, "0")}</p>
          <h1 className="font-display text-[40px] font-semibold leading-[1.1] tracking-tight">{lesson.title}</h1>
          <p className="text-muted">
            {lesson.description ? `${lesson.description} · ` : ""}
            {plural(resources.length, "resource")}
          </p>
        </div>
        <div className="flex flex-wrap items-start gap-2.5">
          <GenerateButton lessonId={lessonId} hasExisting={hasExisting} />
          <Dialog trigger="Edit lesson">
            <TitleDescriptionForm
              action={updateLesson.bind(null, lessonId)}
              submitLabel="Save"
              defaultTitle={lesson.title}
              defaultDescription={lesson.description}
            />
          </Dialog>
          <DeleteButton
            action={deleteLesson.bind(null, courseId, lessonId)}
            label="Delete lesson"
            confirmMessage={`Delete "${lesson.title}" and its resources?`}
          />
        </div>
      </section>

      <div className="flex flex-wrap items-start gap-7">
        <aside className="flex min-w-0 flex-[1_1_280px] flex-col gap-3.5">
          <h2 className="text-[13px] font-semibold uppercase tracking-wider text-muted">Resources</h2>
          {resources.length > 0 && (
            <ul className="flex flex-col gap-2.5">
              {resources.map((r) => (
                <ResourceItem key={r.id} resource={r} />
              ))}
            </ul>
          )}
          <Dialog
            title="Add resource"
            triggerClassName="flex cursor-pointer flex-col items-center gap-1.5 rounded-xl border border-dashed border-line-strong bg-transparent px-3.5 py-5 text-[13px] text-muted hover:bg-sunken"
            trigger={
              <>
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
                >
                  <path d="M12 16V4" />
                  <path d="m6 10 6-6 6 6" />
                  <path d="M4 20h16" />
                </svg>
                <span className="text-sm font-medium text-fg">Add resource</span>
                <span>PDF, transcript, note or link</span>
              </>
            }
          >
            <ResourceCreateForm lessonId={lessonId} />
          </Dialog>
        </aside>

        <div className="flex min-w-0 flex-[999_1_640px] flex-col gap-6">
          <LessonTabs basePath={base} active={tab} counts={{ cards: flashcards.length, ex: exercises.length }} />
          {tab === "explain" && (
            <ExplanationPanel html={explanation} practiceHref={practiceHref} hasExercises={exercises.length > 0} />
          )}
          {tab === "cards" && (
            <FlashcardGrid flashcards={flashcards} progress={progress} reviewHref={`${base}/flashcards`} />
          )}
          {tab === "ex" && <ExerciseList exercises={exercises} practiceHref={practiceHref} />}
        </div>
      </div>
    </main>
  );
}
