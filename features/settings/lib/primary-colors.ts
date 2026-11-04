import type { PrimaryColor } from "../types";

export const PRIMARY_COLORS: PrimaryColor[] = [
  { id: "blue", label: "Blue", value: "#3b82f6", contrast: "#ffffff" },
  { id: "violet", label: "Violet", value: "#8b5cf6", contrast: "#ffffff" },
  { id: "emerald", label: "Emerald", value: "#059669", contrast: "#ffffff" },
  { id: "rose", label: "Rose", value: "#e11d48", contrast: "#ffffff" },
  { id: "amber", label: "Amber", value: "#f59e0b", contrast: "#18181b" },
  { id: "slate", label: "Slate", value: "#71717a", contrast: "#ffffff" },
];

export const DEFAULT_PRIMARY_COLOR = "blue";

export function findPrimaryColor(id: string): PrimaryColor {
  return PRIMARY_COLORS.find((c) => c.id === id) ?? PRIMARY_COLORS.find((c) => c.id === DEFAULT_PRIMARY_COLOR)!;
}
