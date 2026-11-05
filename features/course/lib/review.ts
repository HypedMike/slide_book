import type { FlashcardStatus, Rating } from "../types";

export interface RatingOption {
  id: Rating;
  label: string;
  /** Human readable time until the card comes back. */
  when: string;
  /** SQLite `datetime()` modifier for the next due time. */
  dueModifier: string;
  /** Status the card moves to. */
  status: Exclude<FlashcardStatus, "new">;
}

export const RATINGS: RatingOption[] = [
  { id: "again", label: "Again", when: "< 1 min", dueModifier: "+0 minutes", status: "learning" },
  { id: "hard", label: "Hard", when: "10 min", dueModifier: "+10 minutes", status: "learning" },
  { id: "good", label: "Good", when: "1 day", dueModifier: "+1 day", status: "known" },
  { id: "easy", label: "Easy", when: "4 days", dueModifier: "+4 days", status: "known" },
];

export function findRating(id: string): RatingOption | undefined {
  return RATINGS.find((r) => r.id === id);
}
