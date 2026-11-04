"use server";

import { revalidatePath } from "next/cache";
import { generateStudyMaterial } from "../lib/generation";
import * as repo from "../lib/repository";

export type GenerateResult = { ok: true } | { ok: false; error: string };

export async function generateLessonStudyMaterial(lessonId: string): Promise<GenerateResult> {
  try {
    const lesson = repo.getLesson(lessonId);
    if (!lesson) return { ok: false, error: "Lesson not found" };
    const material = await generateStudyMaterial(lesson, repo.listResources(lessonId));
    repo.replaceStudyMaterial(lessonId, material);
    revalidatePath("/", "layout");
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : "Generation failed" };
  }
}
