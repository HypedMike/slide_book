"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Button } from "@/shared/components/button";
import { buttonClass } from "@/shared/lib/styles";
import { checkExerciseAnswer } from "../actions/check-answer-actions";
import type { AnswerFeedback, AnswerVerdict, Exercise } from "../types";
import { HtmlVisual } from "./html-visual";
import { SourceChip } from "./source-chip";

const VERDICT: Record<AnswerVerdict, { title: string; tone: string }> = {
  correct: { title: "Correct", tone: "text-link" },
  partial: { title: "Almost there", tone: "text-primary" },
  incorrect: { title: "Not quite", tone: "text-primary" },
};

export function ExercisePractice({
  exercise,
  number,
  skipHref,
  nextHref,
  nextLabel,
}: {
  exercise: Exercise;
  number: number;
  /** Where Skip goes (the next exercise, or the lesson after the last one). */
  skipHref: string;
  nextHref: string;
  nextLabel: string;
}) {
  const router = useRouter();
  const [answer, setAnswer] = useState("");
  const [result, setResult] = useState<AnswerFeedback | null>(null);
  const [error, setError] = useState("");
  const [pending, start] = useTransition();

  const check = () =>
    start(async () => {
      setError("");
      const res = await checkExerciseAnswer(exercise.id, answer);
      if (!res.ok) return setError(res.error);
      setResult(res.feedback);
      // Refresh server data so the progress dots reflect a newly completed exercise.
      if (res.feedback.verdict === "correct") router.refresh();
    });

  return (
    <div className="mx-auto flex w-full max-w-[1240px] flex-wrap items-start gap-7 px-6 pb-20 pt-10">
      <main className="flex min-w-0 flex-[999_1_560px] flex-col gap-6">
        <section className="flex flex-col gap-4">
          <p className="font-mono text-[13px] uppercase text-primary">Exercise {String(number).padStart(2, "0")}</p>
          <h1 className="whitespace-pre-wrap text-pretty font-display text-2xl font-semibold leading-snug tracking-tight">
            {exercise.question}
          </h1>
          {exercise.visual && <HtmlVisual html={exercise.visual} title={`Illustration for exercise ${number}`} />}
          {exercise.hint && (
            <details className="rounded-xl border border-line-soft bg-sunken px-4 py-3.5">
              <summary className="cursor-pointer font-medium text-soft">Hint</summary>
              <p className="mt-2.5 whitespace-pre-wrap text-muted">{exercise.hint}</p>
            </details>
          )}
        </section>

        <section className="flex flex-col gap-2.5">
          <label htmlFor="answer" className="font-medium">
            Your answer
          </label>
          <textarea
            id="answer"
            rows={7}
            value={answer}
            onChange={(e) => {
              setAnswer(e.target.value);
              setResult(null);
            }}
            placeholder="Write your answer…"
            className="w-full resize-y rounded-xl border border-line-strong bg-surface px-[18px] py-4 font-mono text-sm leading-[1.7] text-fg outline-none placeholder:text-muted focus:border-primary"
          />
          <div className="flex flex-wrap items-center gap-3">
            <Button size="lg" disabled={pending || !answer.trim()} onClick={check}>
              {pending ? "Checking…" : "Check with AI"}
            </Button>
            <Link href={skipHref} className={buttonClass("secondary", "lg")}>
              Skip
            </Link>
            <span className="text-[13px] text-muted">Graded against your lesson&apos;s resources</span>
          </div>
          {error && (
            <p role="alert" className="text-sm text-red-300">
              {error}
            </p>
          )}
        </section>
      </main>

      <aside aria-live="polite" className="flex min-w-0 flex-[1_1_380px] flex-col gap-4">
        {result ? (
          <section className="overflow-hidden rounded-2xl border border-line bg-surface">
            <div className="flex flex-col border-b border-primary/20 bg-primary-soft px-6 py-5">
              <span className="text-xs font-semibold uppercase tracking-wider text-primary">AI feedback</span>
              <span className={`font-display text-[22px] font-semibold ${VERDICT[result.verdict].tone}`}>
                {VERDICT[result.verdict].title}
              </span>
            </div>
            <div className="flex flex-col gap-4 px-6 py-5">
              <p className="whitespace-pre-wrap text-soft">{result.feedback}</p>
              {result.corrected && (
                <div className="flex flex-col gap-2">
                  <p className="text-xs font-semibold uppercase tracking-wider text-muted">Corrected answer</p>
                  <pre className="whitespace-pre-wrap rounded-[10px] border border-line-soft bg-canvas px-3.5 py-3 font-mono text-[13px] leading-[1.7]">
                    {result.corrected}
                  </pre>
                </div>
              )}
              <details className="rounded-xl border border-line-soft bg-sunken px-4 py-3.5">
                <summary className="cursor-pointer font-medium text-soft">Model answer</summary>
                <pre className="mt-3 whitespace-pre-wrap font-mono text-[13px] leading-[1.7]">{exercise.answer}</pre>
              </details>
              {exercise.source && (
                <p>
                  <SourceChip source={exercise.source} />
                </p>
              )}
            </div>
            <div className="flex flex-wrap justify-end gap-2.5 border-t border-line-soft px-6 py-4">
              <Button variant="secondary" size="lg" onClick={() => setResult(null)}>
                Try again
              </Button>
              <Link
                href={nextHref}
                className="inline-flex h-11 items-center gap-2 rounded-[10px] bg-fg px-[18px] text-sm font-semibold text-canvas no-underline hover:brightness-90"
              >
                {nextLabel}
              </Link>
            </div>
          </section>
        ) : (
          <section className="flex flex-col gap-2 rounded-2xl border border-dashed border-line-strong px-6 py-7 text-muted">
            <span className="font-display text-lg font-semibold text-fg">Feedback appears here</span>
            <span>
              Write your answer, then check it. You&apos;ll see what&apos;s right, what&apos;s missing, and where in the
              resources to look.
            </span>
          </section>
        )}
      </aside>
    </div>
  );
}
