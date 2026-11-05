import Link from "next/link";
import { connection } from "next/server";
import { AiSettingsForm } from "../components/ai-settings-form";
import { ThemeSettingsForm } from "../components/theme-settings-form";
import { getThemeSettings } from "../lib/repository";

export async function SettingsView() {
  await connection();

  return (
    <main className="mx-auto flex w-full max-w-[720px] flex-col gap-8 px-6 pb-20 pt-12">
      <h1 className="font-display text-[40px] font-semibold leading-[1.1] tracking-tight">Settings</h1>

      <section className="flex flex-col gap-4 rounded-2xl border border-line bg-surface p-7">
        <h2 className="font-display text-xl font-semibold">Appearance</h2>
        <ThemeSettingsForm settings={getThemeSettings()} />
      </section>

      <section className="flex flex-col gap-4 rounded-2xl border border-line bg-surface p-7">
        <h2 className="font-display text-xl font-semibold">AI</h2>
        <AiSettingsForm />
        <Link href="/settings/logs" className="text-sm font-medium text-primary no-underline hover:underline">
          View AI logs and token usage →
        </Link>
      </section>
    </main>
  );
}
