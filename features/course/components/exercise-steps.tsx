import Link from "next/link";
import type { Exercise } from "../types";

/** Row of progress pills, one per exercise, linking to each exercise. */
export function ExerciseSteps({
  exercises,
  current,
  basePath,
}: {
  exercises: Exercise[];
  current: number;
  basePath: string;
}) {
  const done = exercises.filter((e) => e.completed).length;
  return (
    <div className="flex flex-[1_1_260px] items-center justify-end gap-2.5">
      <ol aria-label="Exercise progress" className="flex items-center gap-1.5">
        {exercises.map((e, i) => (
          <li key={e.id}>
            <Link
              href={`${basePath}?n=${i + 1}`}
              aria-label={`Exercise ${i + 1}${e.completed ? ", done" : ""}${i + 1 === current ? ", current" : ""}`}
              aria-current={i + 1 === current ? "step" : undefined}
              className="flex h-6 w-6 items-center justify-center"
            >
              <span
                className={`block h-1.5 w-full rounded-full ${
                  i + 1 === current ? "bg-primary" : e.completed ? "bg-link" : "bg-line"
                }`}
              />
            </Link>
          </li>
        ))}
      </ol>
      <span className="font-mono text-[13px] text-muted">
        {done} / {exercises.length}
      </span>
    </div>
  );
}
