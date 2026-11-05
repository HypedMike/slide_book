import { Suspense } from "react";
import { CoursesView } from "@/features/course";

export default function Home() {
  return (
    <Suspense>
      <CoursesView />
    </Suspense>
  );
}
