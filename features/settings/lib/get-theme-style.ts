import "server-only";
import type { CSSProperties } from "react";
import { cacheTag } from "next/cache";
import { THEME_CACHE_TAG } from "./theme-cache-tag";
import { findPrimaryColor } from "./primary-colors";
import { getThemeSettings } from "./repository";

/** Inline CSS variables for the selected theme; apply on `<html>`. Cached until the theme is saved. */
export async function getThemeStyle(): Promise<CSSProperties> {
  "use cache";
  cacheTag(THEME_CACHE_TAG);
  const color = findPrimaryColor(getThemeSettings().primary);
  return { "--primary": color.value, "--primary-foreground": color.contrast } as CSSProperties;
}
