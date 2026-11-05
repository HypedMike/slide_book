import { Suspense } from "react";
import { LessonView } from "@/features/course";

export default function LessonPage({
  params,
  searchParams,
}: {
  params: Promise<{ courseId: string; lessonId: string }>;
  searchParams: Promise<{ tab?: string }>;
}) {
  return (
    <Suspense>
      <LessonView params={params} searchParams={searchParams} />
    </Suspense>
  );
}
