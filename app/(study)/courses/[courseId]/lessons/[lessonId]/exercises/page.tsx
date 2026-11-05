import { Suspense } from "react";
import { ExercisePracticeView } from "@/features/course";

export default function ExercisesPage({
  params,
  searchParams,
}: {
  params: Promise<{ courseId: string; lessonId: string }>;
  searchParams: Promise<{ n?: string }>;
}) {
  return (
    <Suspense>
      <ExercisePracticeView params={params} searchParams={searchParams} />
    </Suspense>
  );
}
