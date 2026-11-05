"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Suspense } from "react";

const LINKS = [
  { href: "/", label: "Courses" },
  { href: "/settings", label: "Settings" },
];

export function AppHeader() {
  return (
    <header className="border-b border-line-soft bg-canvas">
      <div className="mx-auto flex w-full max-w-[1200px] flex-wrap items-center gap-6 px-6 py-3.5">
        <Link href="/" className="flex items-center gap-2.5 text-fg no-underline">
          <svg
            aria-hidden="true"
            width="26"
            height="26"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.8"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="text-primary"
          >
            <rect x="3" y="4" width="13" height="16" rx="2" />
            <path d="M8 4v16" />
            <path d="M19 7v12a1 1 0 0 1-1 1h-9" />
          </svg>
          <span className="font-display text-lg font-semibold tracking-tight">Slide Book</span>
        </Link>
        <Suspense fallback={<MainNav pathname={null} />}>
          <PathAwareNav />
        </Suspense>
      </div>
    </header>
  );
}

function PathAwareNav() {
  return <MainNav pathname={usePathname()} />;
}

/** `pathname` is null until it is known (during prerender): no link is marked active. */
function MainNav({ pathname }: { pathname: string | null }) {
  const isActive = (href: string) =>
    pathname !== null && (href === "/" ? !pathname.startsWith("/settings") : pathname.startsWith(href));

  return (
    <nav aria-label="Main" className="flex gap-1">
      {LINKS.map((l) => (
        <Link
          key={l.href}
          href={l.href}
          aria-current={isActive(l.href) ? "page" : undefined}
          className={`rounded-lg px-3 py-2 no-underline ${
            isActive(l.href) ? "bg-raised font-medium text-fg" : "text-muted hover:text-fg"
          }`}
        >
          {l.label}
        </Link>
      ))}
    </nav>
  );
}
