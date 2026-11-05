import "server-only";
import { getDb } from "@/shared/db";
import { ensureCourseSchema } from "./schema";
import { deleteUploads } from "./storage";
import type {
  Course,
  ContinueTarget,
  CourseSummary,
  Exercise,
  Flashcard,
  FlashcardStatus,
  Lesson,
  LessonSummary,
  Progress,
  Rating,
  Resource,
  ResourceKind,
  StudyMaterial,
} from "../types";
import { findRating } from "./review";

const db = () => ensureCourseSchema(getDb());
const id = () => crypto.randomUUID();

type Row = Record<string, string | number | null>;

const toCourse = (r: Row): Course => ({
  id: r.id as string,
  title: r.title as string,
  description: r.description as string,
  university: r.university as string,
  courseName: r.course_name as string,
  createdAt: r.created_at as string,
});
const toLesson = (r: Row): Lesson => ({
  id: r.id as string,
  courseId: r.course_id as string,
  title: r.title as string,
  description: r.description as string,
  createdAt: r.created_at as string,
});
const toResource = (r: Row): Resource => ({
  id: r.id as string,
  lessonId: r.lesson_id as string,
  kind: r.kind as ResourceKind,
  title: r.title as string,
  content: r.content as string,
  url: r.url as string,
  filePath: r.file_path as string,
  createdAt: r.created_at as string,
});

// ---------- courses ----------
const DUE = "(f.status = 'new' OR f.due_at IS NULL OR f.due_at <= datetime('now'))";

/** Progress over every lesson matched by `where` (a clause on alias `l`). */
function progressFor(where: string, params: string[]): Progress {
  const f = db().get<Row>(
    `SELECT COUNT(*) AS total,
            COALESCE(SUM(f.status <> 'new'), 0) AS reviewed,
            COALESCE(SUM(${DUE}), 0) AS due
     FROM flashcards f JOIN lessons l ON l.id = f.lesson_id WHERE ${where}`,
    params,
  )!;
  const e = db().get<Row>(
    `SELECT COUNT(*) AS total, COALESCE(SUM(e.completed), 0) AS completed
     FROM exercises e JOIN lessons l ON l.id = e.lesson_id WHERE ${where}`,
    params,
  )!;
  return {
    flashcardsTotal: Number(f.total),
    flashcardsReviewed: Number(f.reviewed),
    flashcardsDue: Number(f.due),
    exercisesTotal: Number(e.total),
    exercisesCompleted: Number(e.completed),
  };
}

export function getLessonProgress(lessonId: string): Progress {
  return progressFor("l.id = ?", [lessonId]);
}

export function listCourses(): CourseSummary[] {
  return db()
    .all<Row>(
      `SELECT c.*,
         (SELECT COUNT(*) FROM lessons l WHERE l.course_id = c.id) AS lesson_count,
         (SELECT COUNT(*) FROM resources r JOIN lessons l ON l.id = r.lesson_id WHERE l.course_id = c.id) AS resource_count,
         (SELECT MAX(l.studied_at) FROM lessons l WHERE l.course_id = c.id) AS last_studied_at
       FROM courses c ORDER BY c.created_at DESC, c.rowid DESC`,
    )
    .map((r) => ({
      ...toCourse(r),
      lessonCount: Number(r.lesson_count),
      resourceCount: Number(r.resource_count),
      lastStudiedAt: (r.last_studied_at as string | null) ?? null,
      progress: progressFor("l.course_id = ?", [r.id as string]),
    }));
}

export function getCourse(courseId: string): Course | undefined {
  const r = db().get<Row>("SELECT * FROM courses WHERE id = ?", [courseId]);
  return r && toCourse(r);
}

export function createCourse(title: string, description: string): string {
  const courseId = id();
  db().run("INSERT INTO courses (id, title, description) VALUES (?, ?, ?)", [courseId, title, description]);
  return courseId;
}

export function updateCourse(courseId: string, title: string, description: string): void {
  db().run("UPDATE courses SET title = ?, description = ? WHERE id = ?", [title, description, courseId]);
}

export function updateCourseSettings(courseId: string, university: string, courseName: string): void {
  db().run("UPDATE courses SET university = ?, course_name = ? WHERE id = ?", [university, courseName, courseId]);
}

export async function deleteCourse(courseId: string): Promise<void> {
  const files = db()
    .all<{ file_path: string }>(
      `SELECT r.file_path FROM resources r JOIN lessons l ON l.id = r.lesson_id WHERE l.course_id = ?`,
      [courseId],
    )
    .map((r) => r.file_path);
  db().run("DELETE FROM courses WHERE id = ?", [courseId]);
  await deleteUploads(files);
}

// ---------- lessons ----------
export function listLessons(courseId: string): Lesson[] {
  return db()
    .all<Row>("SELECT * FROM lessons WHERE course_id = ? ORDER BY created_at, rowid", [courseId])
    .map(toLesson);
}

export function listLessonSummaries(courseId: string): LessonSummary[] {
  return listLessons(courseId).map((l) => ({
    ...l,
    resourceCount: listResources(l.id).length,
    progress: getLessonProgress(l.id),
  }));
}

/** Records study activity on a lesson (drives "pick up where you left off"). */
export function touchLesson(lessonId: string): void {
  db().run("UPDATE lessons SET studied_at = datetime('now') WHERE id = ?", [lessonId]);
}

/** The lesson studied most recently, with everything the dashboard needs to resume it. */
export function getContinueTarget(): ContinueTarget | undefined {
  const row = db().get<Row>("SELECT * FROM lessons WHERE studied_at IS NOT NULL ORDER BY studied_at DESC LIMIT 1");
  if (!row) return undefined;
  const lesson = toLesson(row);
  const course = getCourse(lesson.courseId);
  if (!course) return undefined;
  const next = listExercises(lesson.id).findIndex((e) => !e.completed);
  return {
    course,
    lesson,
    resources: listResources(lesson.id),
    progress: getLessonProgress(lesson.id),
    nextExercise: next >= 0 ? next + 1 : null,
  };
}

export function getLesson(lessonId: string): Lesson | undefined {
  const r = db().get<Row>("SELECT * FROM lessons WHERE id = ?", [lessonId]);
  return r && toLesson(r);
}

export function createLesson(courseId: string, title: string, description: string): string {
  const lessonId = id();
  db().run("INSERT INTO lessons (id, course_id, title, description) VALUES (?, ?, ?, ?)", [
    lessonId,
    courseId,
    title,
    description,
  ]);
  return lessonId;
}

export function updateLesson(lessonId: string, title: string, description: string): void {
  db().run("UPDATE lessons SET title = ?, description = ? WHERE id = ?", [title, description, lessonId]);
}

export async function deleteLesson(lessonId: string): Promise<void> {
  const files = db()
    .all<{ file_path: string }>("SELECT file_path FROM resources WHERE lesson_id = ?", [lessonId])
    .map((r) => r.file_path);
  db().run("DELETE FROM lessons WHERE id = ?", [lessonId]);
  await deleteUploads(files);
}

// ---------- resources ----------
export function listResources(lessonId: string): Resource[] {
  return db()
    .all<Row>("SELECT * FROM resources WHERE lesson_id = ? ORDER BY created_at, rowid", [lessonId])
    .map(toResource);
}

export function getResource(resourceId: string): Resource | undefined {
  const r = db().get<Row>("SELECT * FROM resources WHERE id = ?", [resourceId]);
  return r && toResource(r);
}

export function createResource(
  r: Pick<Resource, "lessonId" | "kind" | "title" | "content" | "url" | "filePath">,
): string {
  const resourceId = id();
  db().run("INSERT INTO resources (id, lesson_id, kind, title, content, url, file_path) VALUES (?, ?, ?, ?, ?, ?, ?)", [
    resourceId,
    r.lessonId,
    r.kind,
    r.title,
    r.content,
    r.url,
    r.filePath,
  ]);
  return resourceId;
}

export function updateResource(resourceId: string, r: Pick<Resource, "title" | "content" | "url">): void {
  db().run("UPDATE resources SET title = ?, content = ?, url = ? WHERE id = ?", [
    r.title,
    r.content,
    r.url,
    resourceId,
  ]);
}

export async function deleteResource(resourceId: string): Promise<void> {
  const res = getResource(resourceId);
  db().run("DELETE FROM resources WHERE id = ?", [resourceId]);
  if (res) await deleteUploads([res.filePath]);
}

// ---------- study material ----------
const toFlashcard = (r: Row): Flashcard => ({
  id: r.id as string,
  lessonId: r.lesson_id as string,
  front: r.front as string,
  back: r.back as string,
  source: r.source as string,
  status: r.status as FlashcardStatus,
});

const toExercise = (r: Row): Exercise => ({
  id: r.id as string,
  lessonId: r.lesson_id as string,
  question: r.question as string,
  answer: r.answer as string,
  hint: r.hint as string,
  visual: r.visual as string,
  source: r.source as string,
  completed: Number(r.completed) === 1,
});

export function listFlashcards(lessonId: string): Flashcard[] {
  return db().all<Row>("SELECT * FROM flashcards WHERE lesson_id = ? ORDER BY position", [lessonId]).map(toFlashcard);
}

/** Flashcards to study now: new ones first, then due ones, in lesson order. */
export function listDueFlashcards(lessonId: string): Flashcard[] {
  return db()
    .all<Row>(
      `SELECT f.* FROM flashcards f WHERE f.lesson_id = ? AND ${DUE}
       ORDER BY (f.status = 'new'), f.position`,
      [lessonId],
    )
    .map(toFlashcard);
}

export function rateFlashcard(flashcardId: string, rating: Rating): void {
  const option = findRating(rating);
  if (!option) throw new Error("Invalid rating");
  const d = db();
  d.transaction(() => {
    const r = d.run("UPDATE flashcards SET status = ?, due_at = datetime('now', ?) WHERE id = ?", [
      option.status,
      option.dueModifier,
      flashcardId,
    ]);
    if (r.changes === 0) throw new Error("Flashcard not found");
    d.run(
      "UPDATE lessons SET studied_at = datetime('now') WHERE id = (SELECT lesson_id FROM flashcards WHERE id = ?)",
      [flashcardId],
    );
  });
}

export function listExercises(lessonId: string): Exercise[] {
  return db().all<Row>("SELECT * FROM exercises WHERE lesson_id = ? ORDER BY position", [lessonId]).map(toExercise);
}

export function getExercise(exerciseId: string): Exercise | undefined {
  const r = db().get<Row>("SELECT * FROM exercises WHERE id = ?", [exerciseId]);
  return r && toExercise(r);
}

export function markExerciseCompleted(exerciseId: string): void {
  db().run("UPDATE exercises SET completed = 1 WHERE id = ?", [exerciseId]);
}

/** The lesson's interactive explanation page ("" if none; older section-based explanations are ignored). */
export function getExplanation(lessonId: string): string {
  const r = db().get<{ sections: string }>("SELECT sections FROM explanations WHERE lesson_id = ?", [lessonId]);
  if (!r) return "";
  try {
    const parsed: unknown = JSON.parse(r.sections);
    return typeof parsed === "string" ? parsed : "";
  } catch {
    return "";
  }
}

/** Replaces the given parts of the lesson's study material (and the progress on flashcards/exercises replaced). */
export function replaceStudyMaterial(lessonId: string, material: Partial<StudyMaterial>): void {
  const d = db();
  d.transaction(() => {
    if (material.explanation) {
      d.run(
        "INSERT INTO explanations (lesson_id, sections) VALUES (?, ?) ON CONFLICT(lesson_id) DO UPDATE SET sections = excluded.sections",
        [lessonId, JSON.stringify(material.explanation)],
      );
    }
    if (material.flashcards) {
      d.run("DELETE FROM flashcards WHERE lesson_id = ?", [lessonId]);
      material.flashcards.forEach((f, i) =>
        d.run("INSERT INTO flashcards (id, lesson_id, front, back, source, position) VALUES (?, ?, ?, ?, ?, ?)", [
          id(),
          lessonId,
          f.front,
          f.back,
          f.source,
          i,
        ]),
      );
    }
    if (material.exercises) {
      d.run("DELETE FROM exercises WHERE lesson_id = ?", [lessonId]);
      material.exercises.forEach((e, i) =>
        d.run(
          "INSERT INTO exercises (id, lesson_id, question, answer, hint, visual, source, position) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
          [id(), lessonId, e.question, e.answer, e.hint, e.visual, e.source, i],
        ),
      );
    }
  });
}
