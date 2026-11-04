export type ResourceKind = "pdf" | "transcript" | "note" | "link";

export const RESOURCE_KINDS: ResourceKind[] = ["pdf", "transcript", "note", "link"];

export interface Course {
  id: string;
  title: string;
  description: string;
  createdAt: string;
}

export interface CourseSummary extends Course {
  lessonCount: number;
}

export interface Lesson {
  id: string;
  courseId: string;
  title: string;
  description: string;
  createdAt: string;
}

export interface Resource {
  id: string;
  lessonId: string;
  kind: ResourceKind;
  title: string;
  /** Text used as AI context (extracted PDF text, transcript, note). */
  content: string;
  /** Only for `link` resources. */
  url: string;
  /** Path of the stored upload (pdf). */
  filePath: string;
  createdAt: string;
}

export interface Flashcard {
  id: string;
  lessonId: string;
  front: string;
  back: string;
}

export interface Exercise {
  id: string;
  lessonId: string;
  question: string;
  answer: string;
  hint: string;
}

export interface StudyMaterial {
  flashcards: Pick<Flashcard, "front" | "back">[];
  exercises: Pick<Exercise, "question" | "answer" | "hint">[];
}

export type AnswerVerdict = "correct" | "partial" | "incorrect";

export interface AnswerFeedback {
  verdict: AnswerVerdict;
  /** What is right, what is wrong or missing. */
  feedback: string;
  /** The student's answer rewritten so it is correct and complete. */
  corrected: string;
}
