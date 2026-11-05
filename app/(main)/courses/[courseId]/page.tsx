import { Suspense } from "react";
import { CourseView } from "@/features/course";

export default function CoursePage({ params }: { params: Promise<{ courseId: string }> }) {
  return (
    <Suspense>
      <CourseView params={params} />
    </Suspense>
  );
}
