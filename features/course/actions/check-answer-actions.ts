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
    const feedback = await checkAnswer(lesson, exercise, answer);
    if (feedback.verdict === "correct") repo.markExerciseCompleted(exercise.id);
    repo.touchLesson(lesson.id);
    return { ok: true, feedback };
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : "Could not check the answer" };
  }
}
