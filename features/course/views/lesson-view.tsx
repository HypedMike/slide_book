import Link from "next/link";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { Collapsible } from "@/shared/components/collapsible";
import { DeleteButton } from "@/shared/components/delete-button";
import { TitleDescriptionForm } from "@/shared/components/title-description-form";
import { deleteLesson, updateLesson } from "../actions/lesson-actions";
import { ExerciseList } from "../components/exercise-list";
import { FlashcardList } from "../components/flashcard-list";
import { GenerateButton } from "../components/generate-button";
import { ResourceCreateForm } from "../components/resource-create-form";
import { ResourceItem } from "../components/resource-item";
import { getCourse, getLesson, listExercises, listFlashcards, listResources } from "../lib/repository";

export async function LessonView({ params }: { params: Promise<{ courseId: string; lessonId: string }> }) {
  const { courseId, lessonId } = await params;
  await connection();
  const course = getCourse(courseId);
  const lesson = getLesson(lessonId);
  if (!course || !lesson || lesson.courseId !== courseId) notFound();

  const resources = listResources(lessonId);
  const flashcards = listFlashcards(lessonId);
  const exercises = listExercises(lessonId);
  const hasExisting = flashcards.length + exercises.length > 0;

  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-6 py-10">
      <Link href={`/courses/${courseId}`} className="text-sm text-zinc-500 hover:underline">← {course.title}</Link>
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold">{lesson.title}</h1>
          {lesson.description && <p className="mt-1 text-zinc-600 dark:text-zinc-400">{lesson.description}</p>}
        </div>
        <DeleteButton
          action={deleteLesson.bind(null, courseId, lessonId)}
          label="Delete lesson"
          confirmMessage={`Delete "${lesson.title}" and its resources?`}
        />
      </div>
      <Collapsible summary="Edit lesson">
        <TitleDescriptionForm
          action={updateLesson.bind(null, lessonId)}
          submitLabel="Save"
          defaultTitle={lesson.title}
          defaultDescription={lesson.description}
        />
      </Collapsible>

      <h2 className="text-lg font-semibold">Resources</h2>
      {resources.length > 0 && (
        <ul className="flex flex-col gap-3">
          {resources.map((r) => (
            <ResourceItem key={r.id} resource={r} />
          ))}
        </ul>
      )}
      <Collapsible summary="Add resource">
        <ResourceCreateForm lessonId={lessonId} />
      </Collapsible>

      <h2 className="text-lg font-semibold">Study material</h2>
      <GenerateButton lessonId={lessonId} hasExisting={hasExisting} />
      {flashcards.length > 0 && (
        <>
          <h3 className="font-medium">Flashcards ({flashcards.length})</h3>
          <FlashcardList flashcards={flashcards} />
        </>
      )}
      {exercises.length > 0 && (
        <>
          <h3 className="font-medium">Exercises ({exercises.length})</h3>
          <ExerciseList exercises={exercises} />
        </>
      )}
    </main>
  );
}
