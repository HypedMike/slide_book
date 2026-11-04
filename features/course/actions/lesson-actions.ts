"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import * as repo from "../lib/repository";

const text = (f: FormData, k: string) => String(f.get(k) ?? "").trim();

export async function createLesson(courseId: string, formData: FormData): Promise<void> {
  const title = text(formData, "title");
  if (!title) throw new Error("Title is required");
  const id = repo.createLesson(courseId, title, text(formData, "description"));
  revalidatePath("/", "layout");
  redirect(`/courses/${courseId}/lessons/${id}`);
}

export async function updateLesson(lessonId: string, formData: FormData): Promise<void> {
  const title = text(formData, "title");
  if (!title) throw new Error("Title is required");
  repo.updateLesson(lessonId, title, text(formData, "description"));
  revalidatePath("/", "layout");
}

export async function deleteLesson(courseId: string, lessonId: string): Promise<void> {
  await repo.deleteLesson(lessonId);
  revalidatePath("/", "layout");
  redirect(`/courses/${courseId}`);
}
