import { notFound } from "next/navigation";
import { connection } from "next/server";
import { FlashcardReviewer } from "../components/flashcard-reviewer";
import { getLesson, listDueFlashcards } from "../lib/repository";

export async function FlashcardReviewView({ params }: { params: Promise<{ courseId: string; lessonId: string }> }) {
  const { courseId, lessonId } = await params;
  await connection();
  const lesson = getLesson(lessonId);
  if (!lesson || lesson.courseId !== courseId) notFound();

  return (
    <FlashcardReviewer
      cards={listDueFlashcards(lessonId)}
      lessonTitle={lesson.title}
      lessonHref={`/courses/${courseId}/lessons/${lessonId}?tab=cards`}
    />
  );
}
