"use client";

import { useState, useTransition } from "react";
import { Button } from "@/shared/components/button";
import { generateLessonStudyMaterial } from "../actions/generate-actions";
import { GenerationProgress } from "./generation-progress";

export function GenerateButton({ lessonId, hasExisting }: { lessonId: string; hasExisting: boolean }) {
  const [pending, start] = useTransition();
  const [error, setError] = useState("");
  const [runId, setRunId] = useState("");

  return (
    <div className="flex flex-col items-end gap-2">
      <Button
        variant={hasExisting ? "secondary" : "primary"}
        disabled={pending}
        onClick={() =>
          start(async () => {
            const id = crypto.randomUUID();
            setRunId(id);
            setError("");
            const res = await generateLessonStudyMaterial(lessonId, id);
            if (!res.ok) setError(res.error);
          })
        }
      >
        <svg
          aria-hidden="true"
          width="16"
          height="16"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
        >
          <path d="M21 12a9 9 0 1 1-3-6.7L21 8" />
          <path d="M21 3v5h-5" />
        </svg>
        {pending ? "Generating… (can take a minute)" : hasExisting ? "Regenerate" : "Generate study material"}
      </Button>
      <GenerationProgress runId={runId} active={pending} />
      {error && (
        <p role="alert" className="max-w-sm text-right text-sm text-red-300">
          {error}
        </p>
      )}
    </div>
  );
}
