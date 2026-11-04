"use server";

import { checkAnswer } from "../lib/grading";
import * as repo from "../lib/repository";
import type { AnswerFeedback } from "../types";

export type CheckAnswerResult = { ok: true; feedback: AnswerFeedback } | { ok: false; error: string };

export async function checkExerciseAnswer(exerciseId: string, answer: string): Promise<CheckAnswerResult> {
  try {
    const exercise = repo.getExercise(exerciseId);
    const lesson = exercise && repo.getLesson(exercise.lessonId);
    if (!exercise || !lesson) return { ok: false, error: "Exercise not found" };
    return { ok: true, feedback: await checkAnswer(lesson, exercise, answer) };
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : "Could not check the answer" };
  }
}
