"use client";

import { useRef, type ReactNode } from "react";
import { Button } from "./button";

/**
 * A button that opens a modal dialog. The dialog closes on Escape, on a
 * backdrop click, with the Close button, and after a contained form submits.
 */
export function Dialog({
  trigger,
  title,
  children,
}: {
  /** Label of the button that opens the dialog. */
  trigger: string;
  /** Dialog heading; defaults to the trigger label. */
  title?: string;
  children: ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);

  return (
    <>
      <Button type="button" variant="secondary" onClick={() => ref.current?.showModal()}>
        {trigger}
      </Button>
      <dialog
        ref={ref}
        onClick={(e) => {
          if (e.target === ref.current) ref.current?.close();
        }}
        className="m-auto w-full max-w-lg rounded-lg border border-zinc-200 bg-white p-0 text-zinc-900 backdrop:bg-black/50 dark:border-zinc-700 dark:bg-zinc-800 dark:text-zinc-50"
      >
        <div
          className="flex flex-col gap-4 p-5"
          onSubmit={(e) => {
            // A child may cancel the submit (e.g. declined confirmation).
            if (!e.defaultPrevented) ref.current?.close();
          }}
        >
          <div className="flex items-center justify-between gap-4">
            <h2 className="text-base font-semibold">{title ?? trigger}</h2>
            <Button type="button" variant="secondary" onClick={() => ref.current?.close()}>
              Close
            </Button>
          </div>
          {children}
        </div>
      </dialog>
    </>
  );
}
