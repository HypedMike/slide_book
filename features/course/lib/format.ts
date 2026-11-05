import type { Progress } from "../types";

export const plural = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

/** Parses SQLite's UTC `YYYY-MM-DD HH:MM:SS` timestamp. */
function parseUtc(value: string): Date {
  return new Date(`${value.replace(" ", "T")}Z`);
}

/** "Studied today", "Studied yesterday", "Studied 3 days ago" or "Not started". */
export function studiedLabel(lastStudiedAt: string | null): string {
  if (!lastStudiedAt) return "Not started";
  const startOfDay = (d: Date) => new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
  const days = Math.round((startOfDay(new Date()) - startOfDay(parseUtc(lastStudiedAt))) / 86_400_000);
  if (days <= 0) return "Studied today";
  if (days === 1) return "Studied yesterday";
  return `Studied ${days} days ago`;
}

/** Combined flashcard + exercise completion of `progress`, as a value out of `max`. */
export function overallProgress(p: Progress): { value: number; max: number } {
  return { value: p.flashcardsReviewed + p.exercisesCompleted, max: p.flashcardsTotal + p.exercisesTotal };
}
