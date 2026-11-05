import Link from "next/link";
import type { ReactNode } from "react";

/** Slim header used by the full-screen study modes: exit button, title and a right-hand progress slot. */
export function StudyHeader({
  exitHref,
  exitLabel,
  title,
  subtitle,
  children,
}: {
  exitHref: string;
  exitLabel: string;
  title: string;
  subtitle: string;
  children: ReactNode;
}) {
  return (
    <header className="border-b border-line-soft">
      <div className="mx-auto flex w-full max-w-[1240px] flex-wrap items-center gap-5 px-6 py-3.5">
        <Link
          href={exitHref}
          aria-label={exitLabel}
          className="inline-flex size-10 items-center justify-center rounded-[10px] border border-line-strong text-fg hover:bg-raised"
        >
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
            <path d="M6 6l12 12M18 6 6 18" />
          </svg>
        </Link>
        <div className="flex min-w-0 flex-col">
          <span className="font-display font-semibold">{title}</span>
          <span className="truncate text-[13px] text-muted">{subtitle}</span>
        </div>
        {children}
      </div>
    </header>
  );
}
