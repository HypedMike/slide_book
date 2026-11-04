import Link from "next/link";
import { connection } from "next/server";
import { AiSettingsForm } from "../components/ai-settings-form";
import { ThemeSettingsForm } from "../components/theme-settings-form";
import { getThemeSettings } from "../lib/repository";

export async function SettingsView() {
  await connection();

  return (
    <main className="mx-auto flex w-full max-w-2xl flex-col gap-6 px-6 py-10">
      <div>
        <Link href="/" className="text-sm text-zinc-500 hover:underline">
          ← Back
        </Link>
        <h1 className="mt-2 text-2xl font-semibold">Settings</h1>
      </div>

      <section className="flex flex-col gap-3">
        <h2 className="text-lg font-medium">Appearance</h2>
        <ThemeSettingsForm settings={getThemeSettings()} />
      </section>

      <section className="flex flex-col gap-3">
        <h2 className="text-lg font-medium">AI</h2>
        <AiSettingsForm />
      </section>
    </main>
  );
}
