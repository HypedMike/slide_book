import { notFound } from "next/navigation";
import { connection } from "next/server";
import { ExercisePractice } from "../components/exercise-practice";
import { ExerciseSteps } from "../components/exercise-steps";
import { StudyHeader } from "../components/study-header";
import { getLesson, listExercises } from "../lib/repository";

export async function ExercisePracticeView({
  params,
  searchParams,
}: {
  params: Promise<{ courseId: string; lessonId: string }>;
  searchParams: Promise<{ n?: string }>;
}) {
  const { courseId, lessonId } = await params;
  const { n } = await searchParams;
  await connection();
  const lesson = getLesson(lessonId);
  if (!lesson || lesson.courseId !== courseId) notFound();

  const exercises = listExercises(lessonId);
  const lessonHref = `/courses/${courseId}/lessons/${lessonId}?tab=ex`;
  if (exercises.length === 0) notFound();

  // Default to the first unfinished exercise (or the first one when all are done).
  const requested = Number.parseInt(n ?? "", 10);
  const firstOpen = exercises.findIndex((e) => !e.completed);
  const number = requested >= 1 && requested <= exercises.length ? requested : firstOpen >= 0 ? firstOpen + 1 : 1;
  const exercise = exercises[number - 1];
  const basePath = `/courses/${courseId}/lessons/${lessonId}/exercises`;
  const isLast = number === exercises.length;

  return (
    <div className="flex min-h-screen flex-col">
      <StudyHeader exitHref={lessonHref} exitLabel="Exit exercises" title="Exercises" subtitle={lesson.title}>
        <ExerciseSteps exercises={exercises} current={number} basePath={basePath} />
      </StudyHeader>
      <ExercisePractice
        key={exercise.id}
        exercise={exercise}
        number={number}
        skipHref={isLast ? lessonHref : `${basePath}?n=${number + 1}`}
        nextHref={isLast ? lessonHref : `${basePath}?n=${number + 1}`}
        nextLabel={isLast ? "Finish" : "Next exercise"}
      />
    </div>
  );
}
