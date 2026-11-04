import "server-only";
import { getDb } from "@/shared/db";
import { ensureCourseSchema } from "./schema";
import { deleteUploads } from "./storage";
import type {
  Course,
  CourseSummary,
  Exercise,
  Flashcard,
  Lesson,
  Resource,
  ResourceKind,
  StudyMaterial,
} from "../types";

const db = () => ensureCourseSchema(getDb());
const id = () => crypto.randomUUID();

type Row = Record<string, string | number | null>;

const toCourse = (r: Row): Course => ({
  id: r.id as string,
  title: r.title as string,
  description: r.description as string,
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
export function listCourses(): CourseSummary[] {
  return db()
    .all<Row>(
      `SELECT c.*, (SELECT COUNT(*) FROM lessons l WHERE l.course_id = c.id) AS lesson_count
       FROM courses c ORDER BY c.created_at DESC, c.rowid DESC`,
    )
    .map((r) => ({ ...toCourse(r), lessonCount: Number(r.lesson_count) }));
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
  db().run(
    "INSERT INTO resources (id, lesson_id, kind, title, content, url, file_path) VALUES (?, ?, ?, ?, ?, ?, ?)",
    [resourceId, r.lessonId, r.kind, r.title, r.content, r.url, r.filePath],
  );
  return resourceId;
}

export function updateResource(
  resourceId: string,
  r: Pick<Resource, "title" | "content" | "url">,
): void {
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
export function listFlashcards(lessonId: string): Flashcard[] {
  return db()
    .all<Row>("SELECT * FROM flashcards WHERE lesson_id = ? ORDER BY position", [lessonId])
    .map((r) => ({
      id: r.id as string,
      lessonId: r.lesson_id as string,
      front: r.front as string,
      back: r.back as string,
    }));
}

export function listExercises(lessonId: string): Exercise[] {
  return db()
    .all<Row>("SELECT * FROM exercises WHERE lesson_id = ? ORDER BY position", [lessonId])
    .map((r) => ({
      id: r.id as string,
      lessonId: r.lesson_id as string,
      question: r.question as string,
      answer: r.answer as string,
      hint: r.hint as string,
    }));
}

export function getExercise(exerciseId: string): Exercise | undefined {
  const r = db().get<Row>("SELECT * FROM exercises WHERE id = ?", [exerciseId]);
  return (
    r && {
      id: r.id as string,
      lessonId: r.lesson_id as string,
      question: r.question as string,
      answer: r.answer as string,
      hint: r.hint as string,
    }
  );
}

/** Replaces any existing flashcards/exercises for the lesson. */
export function replaceStudyMaterial(lessonId: string, material: StudyMaterial): void {
  const d = db();
  d.transaction(() => {
    d.run("DELETE FROM flashcards WHERE lesson_id = ?", [lessonId]);
    d.run("DELETE FROM exercises WHERE lesson_id = ?", [lessonId]);
    material.flashcards.forEach((f, i) =>
      d.run("INSERT INTO flashcards (id, lesson_id, front, back, position) VALUES (?, ?, ?, ?, ?)", [
        id(),
        lessonId,
        f.front,
        f.back,
        i,
      ]),
    );
    material.exercises.forEach((e, i) =>
      d.run(
        "INSERT INTO exercises (id, lesson_id, question, answer, hint, position) VALUES (?, ?, ?, ?, ?, ?)",
        [id(), lessonId, e.question, e.answer, e.hint, i],
      ),
    );
  });
}
