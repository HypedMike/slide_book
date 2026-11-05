export type ResourceKind = "pdf" | "transcript" | "note" | "link";

export const RESOURCE_KINDS: ResourceKind[] = ["pdf", "transcript", "note", "link"];

export interface Course {
  id: string;
  title: string;
  description: string;
  /** University the course belongs to; used to personalise the AI explanation. */
  university: string;
  /** Official course name (the title may be a nickname); used to personalise the AI explanation. */
  courseName: string;
  createdAt: string;
}

/** Aggregated study progress over flashcards and exercises. */
export interface Progress {
  flashcardsTotal: number;
  /** Flashcards that have been rated at least once. */
  flashcardsReviewed: number;
  /** Flashcards waiting for review right now (new or due). */
  flashcardsDue: number;
  exercisesTotal: number;
  exercisesCompleted: number;
}

export interface CourseSummary extends Course {
  lessonCount: number;
  resourceCount: number;
  progress: Progress;
  /** UTC `YYYY-MM-DD HH:MM:SS` of the last study activity, if any. */
  lastStudiedAt: string | null;
}

export interface Lesson {
  id: string;
  courseId: string;
  title: string;
  description: string;
  createdAt: string;
}

export interface LessonSummary extends Lesson {
  resourceCount: number;
  progress: Progress;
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

export type FlashcardStatus = "new" | "learning" | "known";

export interface Flashcard {
  id: string;
  lessonId: string;
  front: string;
  back: string;
  /** Where in the resources this card comes from, e.g. "Slides · slide 5". */
  source: string;
  status: FlashcardStatus;
}

export type Rating = "again" | "hard" | "good" | "easy";

export interface Exercise {
  id: string;
  lessonId: string;
  question: string;
  answer: string;
  hint: string;
  /** Optional self-contained HTML (inline CSS, no scripts) illustrating the question, e.g. a code snippet. */
  visual: string;
  source: string;
  completed: boolean;
}

export interface StudyMaterial {
  /** A complete self-contained interactive HTML page (inline CSS/JS), shown in a sandboxed iframe. */
  explanation: string;
  flashcards: Pick<Flashcard, "front" | "back" | "source">[];
  exercises: Pick<Exercise, "question" | "answer" | "hint" | "visual" | "source">[];
}

export interface ContinueTarget {
  course: Course;
  lesson: Lesson;
  resources: Resource[];
  progress: Progress;
  /** 1-based number of the first unfinished exercise, if any. */
  nextExercise: number | null;
}

export type AnswerVerdict = "correct" | "partial" | "incorrect";

export interface AnswerFeedback {
  verdict: AnswerVerdict;
  /** What is right, what is wrong or missing. */
  feedback: string;
  /** The student's answer rewritten so it is correct and complete. */
  corrected: string;
}
