import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { updateCourseSettings } from "../actions/course-actions";
import type { Course } from "../types";

export function CourseSettingsForm({ course }: { course: Course }) {
  return (
    <form action={updateCourseSettings.bind(null, course.id)} className="flex max-w-[560px] flex-col gap-5">
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        University
        <input
          name="university"
          defaultValue={course.university}
          placeholder="e.g. University of Pisa"
          className={inputClass}
        />
      </label>
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        Course name
        <input
          name="courseName"
          defaultValue={course.courseName}
          placeholder={`e.g. ICT Risk Assessment (defaults to "${course.title}")`}
          className={inputClass}
        />
      </label>
      <p className="text-sm text-muted">
        Used to personalise the AI-generated explanations the next time you generate them.
      </p>
      <Button type="submit" className="self-start">
        Save settings
      </Button>
    </form>
  );
}
