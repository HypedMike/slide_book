import type { Exercise } from "../types";
import { ExerciseItem } from "./exercise-item";

export function ExerciseList({ exercises }: { exercises: Exercise[] }) {
  return (
    <ol className="flex list-decimal flex-col gap-5 pl-5">
      {exercises.map((e) => (
        <ExerciseItem key={e.id} exercise={e} />
      ))}
    </ol>
  );
}
