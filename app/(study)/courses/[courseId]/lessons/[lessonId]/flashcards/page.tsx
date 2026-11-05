import { Suspense } from "react";
import { FlashcardReviewView } from "@/features/course";

export default function FlashcardsPage({ params }: { params: Promise<{ courseId: string; lessonId: string }> }) {
  return (
    <Suspense>
      <FlashcardReviewView params={params} />
    </Suspense>
  );
}
