import type { Exercise } from "../types";

export function ExerciseList({ exercises }: { exercises: Exercise[] }) {
  return (
    <ol className="flex list-decimal flex-col gap-3 pl-5">
      {exercises.map((e) => (
        <li key={e.id}>
          <p className="whitespace-pre-wrap font-medium">{e.question}</p>
          {e.hint && (
            <details className="mt-1 text-sm">
              <summary className="cursor-pointer text-zinc-500">Hint</summary>
              <p className="mt-1 whitespace-pre-wrap">{e.hint}</p>
            </details>
          )}
          <details className="mt-1 text-sm">
            <summary className="cursor-pointer text-zinc-500">Answer</summary>
            <p className="mt-1 whitespace-pre-wrap">{e.answer}</p>
          </details>
        </li>
      ))}
    </ol>
  );
}
