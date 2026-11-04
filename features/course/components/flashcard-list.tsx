import type { Flashcard } from "../types";

export function FlashcardList({ flashcards }: { flashcards: Flashcard[] }) {
  return (
    <ul className="grid gap-3 sm:grid-cols-2">
      {flashcards.map((f) => (
        <li key={f.id} className="rounded-lg border border-zinc-200 p-4 dark:border-zinc-700">
          <details>
            <summary className="cursor-pointer font-medium">{f.front}</summary>
            <p className="mt-2 whitespace-pre-wrap text-sm text-zinc-600 dark:text-zinc-400">{f.back}</p>
          </details>
        </li>
      ))}
    </ul>
  );
}
