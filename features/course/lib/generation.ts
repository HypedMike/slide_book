import "server-only";
import { getConfiguredAi } from "@/features/settings";
import type { Course, Lesson, Resource, StudyMaterial } from "../types";

const MAX_CONTEXT_CHARS = 150_000;

const SYSTEM = `You are an expert teacher who writes study material. Respond with a single JSON object and nothing else (no markdown fences, no commentary).`;

const HTML_SYSTEM = `You are an expert teacher who builds interactive study pages. Respond with a single complete, self-contained HTML document and nothing else (no markdown fences, no commentary).`;

const CITATION_RULE = `"source" / "sources" cite where in the resources the material comes from: the resource title plus a slide, page or section when you can tell, otherwise just the resource title. Only use information supported by the resources.`;

/** What each of the three independent AI calls is asked to produce. */
const PARTS = {
  explanation: `Context
I'm a Master's student in Computer Science{{UNIVERSITY}} taking {{COURSE}}. I missed one lesson and attached its slides (the resources below). I have a solid software development background (fullstack, cloud, CI/CD), but risk assessment as a discipline is fairly new to me.

Goal
The exam is a final project where I analyze a security tool. I need to understand this lesson well enough to:
- master the concepts and the vocabulary used in the course, and
- apply them when evaluating a real security tool: what it does, which risks it addresses, its limits and assumptions.

How to explain
- Follow the slides' order, but group slides that cover the same concept.
- For each concept, give the intuition first (what problem it solves), then the formal definition or model, then a concrete example on a realistic ICT system (for example a small company network or a web application).
- Where the slides are terse or skip steps, fill the gaps and mark clearly what you added versus what's on the slides.
- If something on the slides is ambiguous, or you're unsure of the interpretation, say so instead of guessing.
- For each concept, add a short note: "How this applies to analyzing a security tool", meaning what questions I should ask about a tool based on this concept.

Visual and interactive parts
- Build it as an interactive page. Add visualizations only for the hardest or most central parts, not everywhere.
- Where it fits, let me interact with the visuals. For example: change parameters (probability, impact, attacker capabilities) and see how the risk changes; step through an attack path or an attack graph; toggle countermeasures on and off and see the effect.
- After each main section, include 2-3 check questions with explanations of the answers.

Ending
- A summary of key takeaways.
- A short checklist of how this lesson's concepts could be used in the final project.

Before starting
You cannot ask me clarifying questions in this one-shot setting, so do not stop to ask: state any assumption you make about missing context explicitly in the page, in a short "Assumptions and open points" box near the top.

Output format
Return ONE complete HTML document (<!doctype html> through </html>) and nothing else. Rules: a single file with inline <style> and inline <script> (vanilla JS only); no external scripts, stylesheets, fonts, images or network requests (they are blocked); no localStorage or cookies; designed for a dark background (page background #0f1115, light text such as #eceef2, surfaces like #171a20); responsive, readable, with a sticky or top table of contents; SVG or HTML/CSS for visuals. Check questions must be interactive (select an answer, then reveal the explanation). ${CITATION_RULE.replace('"source" / "sources" cite', 'Cite slides inline, e.g. "(Slides · slide 5)", to cite')}`,
  flashcards: `Return JSON with exactly this shape:
{ "flashcards": [{ "front": "question or term", "back": "concise answer or definition", "source": "Resource title · slide 5" }] }
Write 10-20 flashcards covering the key concepts. ${CITATION_RULE}`,
  exercises: `Return JSON with exactly this shape:
{ "exercises": [{ "question": "a practice problem or open question", "answer": "a complete worked solution / model answer", "hint": "a short hint", "visual": "optional HTML (see below), empty string if not needed", "source": "Resource title · slide 5" }] }
Write 5-8 exercises covering the key concepts. ${CITATION_RULE}
"visual" is an optional HTML snippet shown with the question: use it for code snippets, diagrams, tables, trees or formulas that are clearer when drawn than described. The question text must still make sense on its own. Rules for "visual": a self-contained fragment (no <html>/<body>), inline styles or one <style> block only, no scripts, no external images, fonts or links, designed for a dark background (light text, e.g. #eceef2, on transparent or dark surfaces like #171a20), monospace font for code, and compact (it is shown in a box about 260px tall). Never put the answer in the visual.`,
} as const;

type Part = keyof typeof PARTS;

/** Fills the course-specific parts of the explanation prompt from the course settings. */
function personalise(template: string, course: Course): string {
  const university = course.university ? ` (${course.university})` : "";
  const name = course.courseName || course.title;
  return template.replace("{{UNIVERSITY}}", university).replace("{{COURSE}}", name);
}

function buildPrompt(part: Part, lesson: Lesson, course: Course, resources: Resource[]): string {
  let budget = MAX_CONTEXT_CHARS;
  const parts: string[] = [];
  for (const r of resources) {
    const body = r.kind === "link" ? `(link, content not available) ${r.url}` : r.content.slice(0, Math.max(budget, 0));
    if (r.kind !== "link") budget -= body.length;
    parts.push(`### ${r.kind.toUpperCase()}: ${r.title}\n${body}`);
  }
  return `Lesson: ${lesson.title}
${lesson.description ? `Description: ${lesson.description}\n` : ""}
Using ALL of the resources below combined, create study material for this lesson in the same language as the resources.

${personalise(PARTS[part], course)}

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
  explanation: (raw: string): string => extractHtml(raw),
  flashcards: (raw: string): StudyMaterial["flashcards"] =>
    parseList(raw, "flashcards")
      .map((f) => ({ front: str(f.front), back: str(f.back), source: str(f.source) }))
      .filter((f) => f.front && f.back),
  exercises: (raw: string): StudyMaterial["exercises"] =>
    parseList(raw, "exercises")
      .map((e) => ({
        question: str(e.question),
        answer: str(e.answer),
        hint: str(e.hint),
        visual: str(e.visual),
        source: str(e.source),
      }))
      .filter((e) => e.question && e.answer),
};

function extractHtml(raw: string): string {
  const start = raw.search(/<!doctype html|<html/i);
  const end = raw.toLowerCase().lastIndexOf("</html>");
  if (start < 0) throw new Error("AI response did not contain an HTML document");
  return raw.slice(start, end > start ? end + "</html>".length : undefined).trim();
}

async function generatePart<P extends Part>(
  part: P,
  lesson: Lesson,
  course: Course,
  resources: Resource[],
  runId: string,
) {
  const system = part === "explanation" ? HTML_SYSTEM : SYSTEM;
  const raw = await getConfiguredAi(`Generate ${part}`, { detail: lesson.title, runId }).generate(
    buildPrompt(part, lesson, course, resources),
    { system },
  );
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
export async function generateStudyMaterial(
  lesson: Lesson,
  course: Course,
  resources: Resource[],
  runId = "",
): Promise<GenerationResult> {
  const usable = resources.filter((r) => r.content.trim() || r.kind === "link");
  if (!usable.some((r) => r.content.trim())) {
    throw new Error("Add at least one resource with text content (PDF, transcript or note) first.");
  }
  const [explanation, flashcards, exercises] = await Promise.allSettled([
    generatePart("explanation", lesson, course, usable, runId),
    generatePart("flashcards", lesson, course, usable, runId),
    generatePart("exercises", lesson, course, usable, runId),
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
