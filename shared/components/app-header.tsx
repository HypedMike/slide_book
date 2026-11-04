import Link from "next/link";

export function AppHeader() {
  return (
    <header className="border-b border-zinc-200 dark:border-zinc-700">
      <nav className="mx-auto flex w-full max-w-3xl items-center justify-between px-6 py-3">
        <Link href="/" className="font-semibold">
          Slide Book
        </Link>
        <Link href="/settings" className="text-sm text-zinc-600 hover:underline dark:text-zinc-400">
          Settings
        </Link>
      </nav>
    </header>
  );
}
