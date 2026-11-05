import Link from "next/link";

export type LessonTab = "explain" | "cards" | "ex";

export function LessonTabs({
  basePath,
  active,
  counts,
}: {
  basePath: string;
  active: LessonTab;
  counts: { cards: number; ex: number };
}) {
  const tabs: { id: LessonTab; label: string; count: number | null }[] = [
    { id: "explain", label: "Explanation", count: null },
    { id: "cards", label: "Flashcards", count: counts.cards },
    { id: "ex", label: "Exercises", count: counts.ex },
  ];
  return (
    <nav
      aria-label="Study material"
      className="flex flex-wrap gap-1 self-start rounded-xl border border-line bg-sunken p-1"
    >
      {tabs.map((t) => (
        <Link
          key={t.id}
          href={t.id === "explain" ? basePath : `${basePath}?tab=${t.id}`}
          aria-current={t.id === active ? "page" : undefined}
          className={`inline-flex h-10 items-center gap-2 rounded-[9px] px-4 text-sm no-underline ${
            t.id === active ? "bg-line font-semibold text-fg" : "font-medium text-muted hover:text-fg"
          }`}
        >
          {t.label}
          {t.count !== null && <span className="font-mono text-xs opacity-80">{t.count}</span>}
        </Link>
      ))}
    </nav>
  );
}
