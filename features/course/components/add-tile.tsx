import type { ReactNode } from "react";
import { Dialog } from "@/shared/components/dialog";

/** Dashed "add something" tile that opens a dialog containing `children`. */
export function AddTile({
  title,
  description,
  className = "",
  children,
}: {
  title: string;
  description: string;
  className?: string;
  children: ReactNode;
}) {
  return (
    <Dialog
      title={title}
      triggerClassName={`flex cursor-pointer flex-col items-start justify-center gap-2.5 rounded-[14px] border border-dashed border-line-strong bg-transparent p-6 text-left text-fg hover:bg-sunken ${className}`}
      trigger={
        <>
          <span className="flex size-11 items-center justify-center rounded-[10px] border border-line-strong text-muted">
            <svg
              aria-hidden="true"
              width="18"
              height="18"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            >
              <path d="M12 5v14M5 12h14" />
            </svg>
          </span>
          <span className="font-display text-lg font-semibold">{title}</span>
          <span className="max-w-75 text-pretty text-sm text-muted">{description}</span>
        </>
      }
    >
      {children}
    </Dialog>
  );
}
