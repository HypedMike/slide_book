import "server-only";
import { getConfiguredAi } from "@/features/settings";
import type { AnswerFeedback, AnswerVerdict, Exercise, Lesson } from "../types";

const SYSTEM = `You are a supportive teacher correcting a student's answer. Respond with a single JSON object and nothing else (no markdown fences, no commentary). Write in the same language as the question.`;

const VERDICTS: AnswerVerdict[] = ["correct", "partial", "incorrect"];

function buildPrompt(lesson: Lesson, exercise: Exercise, studentAnswer: string): string {
  return `Lesson: ${lesson.title}

QUESTION
${exercise.question}

REFERENCE ANSWER (authoritative)
${exercise.answer}

STUDENT ANSWER
${studentAnswer}

Judge the student's answer against the reference. Accept correct answers that are worded differently.

Return JSON with exactly this shape:
{
  "verdict": "correct" | "partial" | "incorrect",
  "feedback": "short explanation of what is right and what is wrong or missing, addressed to the student",
  "corrected": "the student's own answer fixed and completed: keep their wording and approach where it is right, change only what is wrong or missing"
}`;
}

function parseFeedback(raw: string): AnswerFeedback {
  const start = raw.indexOf("{");
  const end = raw.lastIndexOf("}");
  if (start < 0 || end < start) throw new Error("AI response did not contain JSON");
  const data = JSON.parse(raw.slice(start, end + 1));
  const str = (v: unknown) => (typeof v === "string" ? v.trim() : "");
  const verdict = VERDICTS.includes(data.verdict) ? (data.verdict as AnswerVerdict) : "partial";
  const feedback = str(data.feedback);
  if (!feedback) throw new Error("AI returned no feedback");
  return { verdict, feedback, corrected: str(data.corrected) };
}

export async function checkAnswer(lesson: Lesson, exercise: Exercise, studentAnswer: string): Promise<AnswerFeedback> {
  const answer = studentAnswer.trim();
  if (!answer) throw new Error("Write an answer first.");
  const raw = await getConfiguredAi("Check answer", { detail: lesson.title }).generate(
    buildPrompt(lesson, exercise, answer),
    { system: SYSTEM },
  );
  return parseFeedback(raw);
}
