import "server-only";
import { getConfiguredAi } from "@/features/settings";
import type { ExplanationSection, Lesson, Resource, StudyMaterial } from "../types";

const MAX_CONTEXT_CHARS = 150_000;

const SYSTEM = `You are an expert teacher who writes study material. Respond with a single JSON object and nothing else (no markdown fences, no commentary).`;

const CITATION_RULE = `"source" / "sources" cite where in the resources the material comes from: the resource title plus a slide, page or section when you can tell, otherwise just the resource title. Only use information supported by the resources.`;

/** What each of the three independent AI calls is asked to produce. */
const PARTS = {
  explanation: `Return JSON with exactly this shape:
{ "explanation": [{ "heading": "section title", "body": "2-4 short paragraphs separated by blank lines", "code": "optional code, formula or worked example (empty string if none)", "sources": ["Resource title · slide 5"] }] }
Write 4-8 sections that teach the lesson in a logical order. ${CITATION_RULE}`,
  flashcards: `Return JSON with exactly this shape:
{ "flashcards": [{ "front": "question or term", "back": "concise answer or definition", "source": "Resource title · slide 5" }] }
Write 10-20 flashcards covering the key concepts. ${CITATION_RULE}`,
  exercises: `Return JSON with exactly this shape:
{ "exercises": [{ "question": "a practice problem or open question", "answer": "a complete worked solution / model answer", "hint": "a short hint", "visual": "optional HTML (see below), empty string if not needed", "source": "Resource title · slide 5" }] }
Write 5-8 exercises covering the key concepts. ${CITATION_RULE}
"visual" is an optional HTML snippet shown with the question: use it for code snippets, diagrams, tables, trees or formulas that are clearer when drawn than described. The question text must still make sense on its own. Rules for "visual": a self-contained fragment (no <html>/<body>), inline styles or one <style> block only, no scripts, no external images, fonts or links, designed for a dark background (light text, e.g. #eceef2, on transparent or dark surfaces like #171a20), monospace font for code, and compact (it is shown in a box about 260px tall). Never put the answer in the visual.`,
} as const;

type Part = keyof typeof PARTS;

function buildPrompt(part: Part, lesson: Lesson, resources: Resource[]): string {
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

${PARTS[part]}

RESOURCES
${parts.join("\n\n")}`;
}

const str = (v: unknown) => (typeof v === "string" ? v.trim() : "");

function parseList(raw: string, key: Part): Record<string, unknown>[] {
  const start = raw.indexOf("{");
  const end = raw.lastIndexOf("}");
  if (start < 0 || end < start) throw new Error("AI response did not contain JSON");
  const list = JSON.parse(raw.slice(start, end + 1))[key];
  return Array.isArray(list) ? list : [];
}

const parsers = {
  explanation: (raw: string): ExplanationSection[] =>
    parseList(raw, "explanation")
      .map((s) => ({
        heading: str(s.heading),
        body: str(s.body),
        code: str(s.code),
        sources: (Array.isArray(s.sources) ? s.sources : []).map(str).filter(Boolean),
      }))
      .filter((s) => s.heading && s.body),
  flashcards: (raw: string): StudyMaterial["flashcards"] =>
    parseList(raw, "flashcards")
      .map((f) => ({ front: str(f.front), back: str(f.back), source: str(f.source) }))
      .filter((f) => f.front && f.back),
  exercises: (raw: string): StudyMaterial["exercises"] =>
    parseList(raw, "exercises")
      .map((e) => ({ question: str(e.question), answer: str(e.answer), hint: str(e.hint), visual: str(e.visual), source: str(e.source) }))
      .filter((e) => e.question && e.answer),
};

async function generatePart<P extends Part>(part: P, lesson: Lesson, resources: Resource[]) {
  const raw = await getConfiguredAi().generate(buildPrompt(part, lesson, resources), { system: SYSTEM });
  const result = parsers[part](raw) as ReturnType<(typeof parsers)[P]>;
  if (result.length === 0) throw new Error(`AI returned no ${part}`);
  return result;
}

export interface GenerationResult {
  /** Only the parts that were generated successfully. */
  material: Partial<StudyMaterial>;
  /** One message per part that failed. */
  errors: string[];
}

/** Generates explanation, flashcards and exercises in three parallel AI calls; a failed part does not lose the others. */
export async function generateStudyMaterial(lesson: Lesson, resources: Resource[]): Promise<GenerationResult> {
  const usable = resources.filter((r) => r.content.trim() || r.kind === "link");
  if (!usable.some((r) => r.content.trim())) {
    throw new Error("Add at least one resource with text content (PDF, transcript or note) first.");
  }
  const [explanation, flashcards, exercises] = await Promise.allSettled([
    generatePart("explanation", lesson, usable),
    generatePart("flashcards", lesson, usable),
    generatePart("exercises", lesson, usable),
  ]);

  const material: Partial<StudyMaterial> = {};
  const errors: string[] = [];
  const take = <K extends Part>(key: K, r: PromiseSettledResult<StudyMaterial[K]>) => {
    if (r.status === "fulfilled") material[key] = r.value;
    else errors.push(`${key}: ${r.reason instanceof Error ? r.reason.message : "generation failed"}`);
  };
  take("explanation", explanation);
  take("flashcards", flashcards);
  take("exercises", exercises);
  return { material, errors };
}
