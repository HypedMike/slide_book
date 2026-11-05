"use client";

import Link from "next/link";
import { useState } from "react";
import { ProgressBar } from "@/shared/components/progress-bar";
import { buttonClass } from "@/shared/lib/styles";
import { rateFlashcard } from "../actions/review-actions";
import { RATINGS } from "../lib/review";
import type { Flashcard, Rating } from "../types";
import { SourceChip } from "./source-chip";
import { StudyHeader } from "./study-header";

const STATUS_LABEL = { new: "New", learning: "Learning", known: "Known" } as const;

export function FlashcardReviewer({
  cards,
  lessonTitle,
  lessonHref,
}: {
  cards: Flashcard[];
  lessonTitle: string;
  lessonHref: string;
}) {
  const [queue, setQueue] = useState(cards);
  const [index, setIndex] = useState(0);
  const [done, setDone] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [error, setError] = useState("");

  const card = queue[index];
  const total = cards.length;

  function rate(rating: Rating) {
    // Optimistic: move on right away; a failed save is reported but never blocks studying.
    rateFlashcard(card.id, rating).then((res) => setError(res.ok ? "" : res.error));
    if (rating === "again") setQueue((q) => [...q, card]);
    else setDone((d) => d + 1);
    setIndex((i) => i + 1);
    setFlipped(false);
  }

  return (
    <div className="flex min-h-screen flex-col">
      <StudyHeader exitHref={lessonHref} exitLabel="Exit review" title="Flashcards" subtitle={lessonTitle}>
        <div className="flex flex-[1_1_200px] items-center gap-3">
          <ProgressBar value={done} max={total} label="Cards reviewed" />
          <span className="font-mono text-[13px] text-muted">
            {done} / {total}
          </span>
        </div>
      </StudyHeader>

      <main className="mx-auto flex w-full max-w-[760px] flex-1 flex-col gap-7 px-6 pb-16 pt-14">
        {!card ? (
          <section className="flex flex-col items-start gap-4 rounded-[20px] border border-line bg-surface p-10">
            <h1 className="font-display text-[34px] font-semibold tracking-tight">Session complete</h1>
            <p className="text-muted">
              You reviewed {done} {done === 1 ? "card" : "cards"}. Cards you found hard will come back sooner.
            </p>
            <Link href={lessonHref} className={buttonClass("primary", "lg")}>
              Back to lesson
            </Link>
          </section>
        ) : (
          <>
            <section
              aria-live="polite"
              className="flex min-h-[380px] flex-col gap-6 rounded-[20px] border border-line bg-surface p-10"
            >
              <div className="flex items-center justify-between gap-3 text-[13px] text-muted">
                <span className="inline-flex items-center gap-2">
                  <span aria-hidden="true" className="size-2 rounded-full bg-primary" />
                  {STATUS_LABEL[card.status]}
                </span>
                <span>{flipped ? "Answer" : "Question"}</span>
              </div>
              <h1 className="text-balance font-display text-[34px] font-semibold leading-tight tracking-tight">
                {card.front}
              </h1>
              {flipped ? (
                <div className="flex flex-col gap-4 border-t border-line pt-5">
                  <p className="whitespace-pre-wrap text-pretty text-lg text-soft">{card.back}</p>
                  {card.source && (
                    <p>
                      <SourceChip source={card.source} />
                    </p>
                  )}
                </div>
              ) : (
                <p className="text-muted">Say the answer out loud or in your head, then reveal it.</p>
              )}
            </section>

            {flipped ? (
              <div className="flex flex-col gap-3">
                <p className="text-center text-sm text-muted">How well did you know it?</p>
                <div
                  role="group"
                  aria-label="Rate your recall"
                  className="grid gap-2.5 [grid-template-columns:repeat(auto-fit,minmax(min(140px,100%),1fr))]"
                >
                  {RATINGS.map((r) => (
                    <button
                      key={r.id}
                      type="button"
                      onClick={() => rate(r.id)}
                      className="flex min-h-16 cursor-pointer flex-col items-center gap-0.5 rounded-xl border border-line-strong bg-surface p-3 text-fg hover:bg-raised"
                    >
                      <span className="font-semibold">{r.label}</span>
                      <span className="text-xs text-muted">{r.when}</span>
                    </button>
                  ))}
                </div>
              </div>
            ) : (
              <button
                type="button"
                onClick={() => setFlipped(true)}
                className="h-[52px] cursor-pointer rounded-xl bg-primary text-base font-semibold text-primary-foreground hover:brightness-110"
              >
                Show answer
              </button>
            )}
            {error && (
              <p role="alert" className="text-center text-sm text-red-300">
                {error}
              </p>
            )}
          </>
        )}
      </main>
    </div>
  );
}
