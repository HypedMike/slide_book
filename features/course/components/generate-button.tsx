"use client";

import { useState, useTransition } from "react";
import { Button } from "@/shared/components/button";
import { generateLessonStudyMaterial } from "../actions/generate-actions";

export function GenerateButton({ lessonId, hasExisting }: { lessonId: string; hasExisting: boolean }) {
  const [pending, start] = useTransition();
  const [error, setError] = useState("");

  return (
    <div className="flex flex-col gap-2">
      <Button
        disabled={pending}
        className="self-start"
        onClick={() =>
          start(async () => {
            setError("");
            const res = await generateLessonStudyMaterial(lessonId);
            if (!res.ok) setError(res.error);
          })
        }
      >
        {pending ? "Generating… (can take a minute)" : hasExisting ? "Regenerate flashcards & exercises" : "Generate flashcards & exercises"}
      </Button>
      {error && <p className="text-sm text-red-600">{error}</p>}
    </div>
  );
}
