"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import * as repo from "../lib/repository";

const text = (f: FormData, k: string) => String(f.get(k) ?? "").trim();

export async function createCourse(formData: FormData): Promise<void> {
  const title = text(formData, "title");
  if (!title) throw new Error("Title is required");
  const id = repo.createCourse(title, text(formData, "description"));
  revalidatePath("/", "layout");
  redirect(`/courses/${id}`);
}

export async function updateCourse(courseId: string, formData: FormData): Promise<void> {
  const title = text(formData, "title");
  if (!title) throw new Error("Title is required");
  repo.updateCourse(courseId, title, text(formData, "description"));
  revalidatePath("/", "layout");
}

export async function updateCourseSettings(courseId: string, formData: FormData): Promise<void> {
  repo.updateCourseSettings(courseId, text(formData, "university"), text(formData, "courseName"));
  revalidatePath("/", "layout");
}

export async function deleteCourse(courseId: string): Promise<void> {
  await repo.deleteCourse(courseId);
  revalidatePath("/", "layout");
  redirect("/");
}
