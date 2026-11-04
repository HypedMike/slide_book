"use server";
import { revalidatePath } from "next/cache";
import { saveAiSettings } from "../lib/repository";

export async function saveAiSettingsAction(formData: FormData): Promise<void> {
  saveAiSettings({
    provider: String(formData.get("provider") ?? ""),
    model: String(formData.get("model") ?? ""),
  });
  revalidatePath("/settings");
}
