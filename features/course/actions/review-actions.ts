"use server";

import * as repo from "../lib/repository";
import { findRating } from "../lib/review";

export type RateResult = { ok: true } | { ok: false; error: string };

/** Records how well a flashcard was recalled and schedules its next review. */
export async function rateFlashcard(flashcardId: string, rating: string): Promise<RateResult> {
  try {
    const option = findRating(rating);
    if (!option) return { ok: false, error: "Invalid rating" };
    repo.rateFlashcard(flashcardId, option.id);
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : "Could not save the rating" };
  }
}
