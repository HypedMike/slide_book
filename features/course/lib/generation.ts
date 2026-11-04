import "server-only";
import { getConfiguredAi } from "@/features/settings";
import type { Lesson, Resource, StudyMaterial } from "../types";

const MAX_CONTEXT_CHARS = 150_000;

const SYSTEM = `You are an expert teacher who writes study material. Respond with a single JSON object and nothing else (no markdown fences, no commentary).`;

export function buildPrompt(lesson: Lesson, resources: Resource[]): string {
  let budget = MAX_CONTEXT_CHARS;
  const parts: string[] = [];
  for (const r of resources) {
    const body =
      r.kind === "link" ? `(link, content not available) ${r.url}` : r.content.slice(0, Math.max(budget, 0));
    if (r.kind !== "link") budget -= body.length;
    parts.push(`### ${r.kind.toUpperCase()}: ${r.title}\n${body}`);
  }
  return `Lesson: ${lesson.title}
${lesson.description ? `Description: ${lesson.description}\n` : ""}
Using ALL of the resources below combined, create study material for this lesson in the same language as the resources.

Return JSON with exactly this shape:
{
  "flashcards": [{ "front": "question or term", "back": "concise answer or definition" }],
  "exercises": [{ "question": "a practice problem or open question", "answer": "a complete worked solution / model answer", "hint": "a short hint" }]
}
Produce 10-20 flashcards and 5-8 exercises covering the key concepts. Only use information supported by the resources.

RESOURCES
${parts.join("\n\n")}`;
}

function parseMaterial(raw: string): StudyMaterial {
  const start = raw.indexOf("{");
  const end = raw.lastIndexOf("}");
  if (start < 0 || end < start) throw new Error("AI response did not contain JSON");
  const data = JSON.parse(raw.slice(start, end + 1));
  const str = (v: unknown) => (typeof v === "string" ? v.trim() : "");

  const flashcards = (Array.isArray(data.flashcards) ? data.flashcards : [])
    .map((f: Record<string, unknown>) => ({ front: str(f.front), back: str(f.back) }))
    .filter((f: { front: string; back: string }) => f.front && f.back);
  const exercises = (Array.isArray(data.exercises) ? data.exercises : [])
    .map((e: Record<string, unknown>) => ({
      question: str(e.question),
      answer: str(e.answer),
      hint: str(e.hint),
    }))
    .filter((e: { question: string; answer: string }) => e.question && e.answer);

  if (!flashcards.length && !exercises.length) throw new Error("AI returned no flashcards or exercises");
  return { flashcards, exercises };
}

export async function generateStudyMaterial(lesson: Lesson, resources: Resource[]): Promise<StudyMaterial> {
  const usable = resources.filter((r) => r.content.trim() || r.kind === "link");
  if (!usable.some((r) => r.content.trim())) {
    throw new Error("Add at least one resource with text content (PDF, transcript or note) first.");
  }
  const raw = await getConfiguredAi().generate(buildPrompt(lesson, usable), { system: SYSTEM });
  return parseMaterial(raw);
}
