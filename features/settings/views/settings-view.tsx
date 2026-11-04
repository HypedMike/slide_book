import Link from "next/link";
import { connection } from "next/server";
import { getDefaultAiModel, listAiProviders, SUGGESTED_AI_MODELS } from "@/shared/ai";
import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { saveAiSettingsAction } from "../actions/save-ai-settings";
import { getAiSettings } from "../lib/repository";

export async function SettingsView() {
  await connection();
  const settings = getAiSettings();
  const providers = listAiProviders();
  const defaultModel = getDefaultAiModel(settings.provider);

  return (
    <main className="mx-auto flex w-full max-w-2xl flex-col gap-6 px-6 py-10">
      <div>
        <Link href="/" className="text-sm text-zinc-500 hover:underline">
          ← Back
        </Link>
        <h1 className="mt-2 text-2xl font-semibold">Settings</h1>
      </div>

      <form action={saveAiSettingsAction} className="flex flex-col gap-4">
        <fieldset className="flex flex-col gap-2">
          <legend className="mb-1 text-sm font-medium">AI provider</legend>
          {providers.map((p) => (
            <label
              key={p.id}
              className="flex cursor-pointer items-start gap-3 rounded-md border border-zinc-300 p-3 has-[:checked]:border-zinc-900 dark:border-zinc-700 dark:has-[:checked]:border-zinc-50"
            >
              <input type="radio" name="provider" value={p.id} defaultChecked={p.id === settings.provider} className="mt-1" />
              <span className="flex flex-col gap-0.5">
                <span className="text-sm font-medium">{p.label}</span>
                <span className="text-sm text-zinc-500">{p.description}</span>
                {!p.configured && (
                  <span className="text-xs text-amber-600">{p.requiresEnv} is not set on the server.</span>
                )}
              </span>
            </label>
          ))}
        </fieldset>

        <label className="flex flex-col gap-1">
          <span className="text-sm font-medium">Model (optional)</span>
          <input
            name="model"
            defaultValue={settings.model}
            list="ai-models"
            placeholder={
              defaultModel ? `Default: ${defaultModel}` : "Leave empty for the provider default"
            }
            className={inputClass}
          />
          <datalist id="ai-models">
            {SUGGESTED_AI_MODELS.map((m) => (
              <option key={m} value={m} />
            ))}
          </datalist>
          <span className="text-xs text-zinc-500">
            Empty uses the AI_MODEL env var, then the provider default.
          </span>
        </label>

        <Button type="submit" className="self-start">
          Save
        </Button>
      </form>
    </main>
  );
}
