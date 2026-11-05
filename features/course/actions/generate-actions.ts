"use server";

import { revalidatePath } from "next/cache";
import { generateStudyMaterial } from "../lib/generation";
import * as repo from "../lib/repository";

export type GenerateResult = { ok: true } | { ok: false; error: string };

export async function generateLessonStudyMaterial(lessonId: string, runId: string): Promise<GenerateResult> {
  try {
    const lesson = repo.getLesson(lessonId);
    if (!lesson) return { ok: false, error: "Lesson not found" };
    const course = repo.getCourse(lesson.courseId);
    if (!course) return { ok: false, error: "Course not found" };
    const { material, errors } = await generateStudyMaterial(lesson, course, repo.listResources(lessonId), runId);
    if (Object.keys(material).length > 0) {
      repo.replaceStudyMaterial(lessonId, material);
      revalidatePath("/", "layout");
    }
    if (errors.length > 0) {
      const saved = Object.keys(material);
      const note = saved.length > 0 ? ` Saved: ${saved.join(", ")}. Existing material for the rest was kept.` : "";
      return { ok: false, error: `Could not generate ${errors.join("; ")}.${note}` };
    }
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : "Generation failed" };
  }
}
