import { Suspense } from "react";
import { CourseSettingsView } from "@/features/course";

export default function CourseSettingsPage({ params }: { params: Promise<{ courseId: string }> }) {
  return (
    <Suspense>
      <CourseSettingsView params={params} />
    </Suspense>
  );
}
