"use server";
import { updateTag } from "next/cache";
import { saveThemeSettings } from "../lib/repository";
import { THEME_CACHE_TAG } from "../lib/theme-cache-tag";

export async function saveThemeSettingsAction(formData: FormData): Promise<void> {
  saveThemeSettings({ primary: String(formData.get("primary") ?? "") });
  updateTag(THEME_CACHE_TAG);
}
