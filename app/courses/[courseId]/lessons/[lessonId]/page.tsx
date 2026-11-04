import { Suspense } from "react";
import { LessonView } from "@/features/course";

export default function LessonPage({ params }: { params: Promise<{ courseId: string; lessonId: string }> }) {
  return (
    <Suspense>
      <LessonView params={params} />
    </Suspense>
  );
}
