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
  triggerClassName,
  children,
}: {
  /** Content of the button that opens the dialog. */
  trigger: ReactNode;
  /** Dialog heading; required when `trigger` is not a plain string. */
  title?: string;
  /** Replaces the default secondary-button styling of the trigger. */
  triggerClassName?: string;
  children: ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  const open = () => ref.current?.showModal();

  return (
    <>
      {triggerClassName ? (
        <button type="button" onClick={open} className={triggerClassName}>
          {trigger}
        </button>
      ) : (
        <Button type="button" variant="secondary" onClick={open}>
          {trigger}
        </Button>
      )}
      <dialog
        ref={ref}
        onClick={(e) => {
          if (e.target === ref.current) ref.current?.close();
        }}
        className="m-auto w-full max-w-lg rounded-2xl border border-line bg-surface p-0 text-fg backdrop:bg-black/70"
      >
        <div
          className="flex flex-col gap-4 p-6"
          onSubmit={(e) => {
            // A child may cancel the submit (e.g. declined confirmation).
            if (!e.defaultPrevented) ref.current?.close();
          }}
        >
          <div className="flex items-center justify-between gap-4">
            <h2 className="font-display text-lg font-semibold">
              {title ?? (typeof trigger === "string" ? trigger : "")}
            </h2>
            <Button type="button" variant="ghost" size="sm" onClick={() => ref.current?.close()}>
              Close
            </Button>
          </div>
          {children}
        </div>
      </dialog>
    </>
  );
}
