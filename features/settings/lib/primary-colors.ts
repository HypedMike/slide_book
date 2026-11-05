import type { PrimaryColor } from "../types";

export const PRIMARY_COLORS: PrimaryColor[] = [
  { id: "amber", label: "Amber", value: "#f5b544", contrast: "#1a1406" },
  { id: "blue", label: "Blue", value: "#8ab8ff", contrast: "#0b1426" },
  { id: "violet", label: "Violet", value: "#b89cff", contrast: "#160f29" },
  { id: "teal", label: "Teal", value: "#6fd3b8", contrast: "#07201a" },
];

export const DEFAULT_PRIMARY_COLOR = "amber";

export function findPrimaryColor(id: string): PrimaryColor {
  return PRIMARY_COLORS.find((c) => c.id === id) ?? PRIMARY_COLORS.find((c) => c.id === DEFAULT_PRIMARY_COLOR)!;
}
