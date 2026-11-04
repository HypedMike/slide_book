"use server";

import { revalidatePath } from "next/cache";
import * as repo from "../lib/repository";
import { extractPdfText } from "../lib/pdf";
import { deleteUploads, saveUpload } from "../lib/storage";
import { RESOURCE_KINDS, type ResourceKind } from "../types";

const text = (f: FormData, k: string) => String(f.get(k) ?? "").trim();

export async function createResource(lessonId: string, formData: FormData): Promise<void> {
  const kind = text(formData, "kind") as ResourceKind;
  if (!RESOURCE_KINDS.includes(kind)) throw new Error("Invalid resource kind");

  let title = text(formData, "title");
  let content = "";
  let url = "";
  let filePath = "";

  if (kind === "pdf") {
    const file = formData.get("file");
    if (!(file instanceof File) || file.size === 0) throw new Error("Choose a PDF file");
    const bytes = new Uint8Array(await file.arrayBuffer());
    content = await extractPdfText(bytes);
    filePath = await saveUpload(bytes, "pdf");
    title ||= file.name;
  } else if (kind === "link") {
    url = text(formData, "url");
    if (!url) throw new Error("URL is required");
    title ||= url;
  } else {
    content = text(formData, "content");
    if (!content) throw new Error("Content is required");
    title ||= kind === "transcript" ? "Transcript" : "Note";
  }

  try {
    repo.createResource({ lessonId, kind, title, content, url, filePath });
  } catch (e) {
    await deleteUploads([filePath]);
    throw e;
  }
  revalidatePath("/", "layout");
}

export async function updateResource(resourceId: string, formData: FormData): Promise<void> {
  const existing = repo.getResource(resourceId);
  if (!existing) throw new Error("Resource not found");
  const title = text(formData, "title") || existing.title;
  // PDF text is extracted from the file and not editable.
  const content = existing.kind === "pdf" || existing.kind === "link" ? existing.content : text(formData, "content");
  const url = existing.kind === "link" ? text(formData, "url") || existing.url : existing.url;
  repo.updateResource(resourceId, { title, content, url });
  revalidatePath("/", "layout");
}

export async function deleteResource(resourceId: string): Promise<void> {
  await repo.deleteResource(resourceId);
  revalidatePath("/", "layout");
}
