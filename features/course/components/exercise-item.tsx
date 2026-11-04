"use client";

import { useState, useTransition } from "react";
import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { checkExerciseAnswer } from "../actions/check-answer-actions";
import type { AnswerFeedback, AnswerVerdict, Exercise } from "../types";

const VERDICT_STYLE: Record<AnswerVerdict, { label: string; className: string }> = {
  correct: { label: "Correct", className: "text-emerald-600" },
  partial: { label: "Partly correct", className: "text-amber-600" },
  incorrect: { label: "Not quite", className: "text-red-600" },
};

export function ExerciseItem({ exercise }: { exercise: Exercise }) {
  const [answer, setAnswer] = useState("");
  const [result, setResult] = useState<AnswerFeedback | null>(null);
  const [error, setError] = useState("");
  const [pending, start] = useTransition();

  const check = () =>
    start(async () => {
      setError("");
      const res = await checkExerciseAnswer(exercise.id, answer);
      if (res.ok) setResult(res.feedback);
      else setError(res.error);
    });

  return (
    <li>
      <p className="whitespace-pre-wrap font-medium">{exercise.question}</p>
      {exercise.hint && (
        <details className="mt-1 text-sm">
          <summary className="cursor-pointer text-zinc-500">Hint</summary>
          <p className="mt-1 whitespace-pre-wrap">{exercise.hint}</p>
        </details>
      )}

      <div className="mt-2 flex flex-col gap-2">
        <textarea
          rows={3}
          value={answer}
          onChange={(e) => {
            setAnswer(e.target.value);
            setResult(null);
          }}
          placeholder="Write your answer…"
          className={inputClass}
        />
        <Button type="button" disabled={pending || !answer.trim()} onClick={check} className="self-start">
          {pending ? "Checking…" : "Check with AI"}
        </Button>
        {error && <p className="text-sm text-red-600">{error}</p>}
        {result && (
          <div className="flex flex-col gap-2 rounded-md border border-zinc-200 p-3 text-sm dark:border-zinc-700">
            <p className={`font-medium ${VERDICT_STYLE[result.verdict].className}`}>
              {VERDICT_STYLE[result.verdict].label}
            </p>
            <p className="whitespace-pre-wrap">{result.feedback}</p>
            {result.corrected && (
              <div>
                <p className="text-xs font-medium uppercase text-zinc-500">Corrected answer</p>
                <p className="mt-1 whitespace-pre-wrap">{result.corrected}</p>
              </div>
            )}
          </div>
        )}
      </div>

      <details className="mt-2 text-sm">
        <summary className="cursor-pointer text-zinc-500">Model answer</summary>
        <p className="mt-1 whitespace-pre-wrap">{exercise.answer}</p>
      </details>
    </li>
  );
}
