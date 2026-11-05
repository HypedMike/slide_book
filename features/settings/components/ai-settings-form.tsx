import { getDefaultAiModel, listAiProviders, SUGGESTED_AI_MODELS } from "@/shared/ai";
import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { saveAiSettingsAction } from "../actions/save-ai-settings";
import { getAiSettings } from "../lib/repository";

export function AiSettingsForm() {
  const settings = getAiSettings();
  const providers = listAiProviders();
  const defaultModel = getDefaultAiModel(settings.provider);

  return (
    <form action={saveAiSettingsAction} className="flex flex-col gap-4">
      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-medium">AI provider</legend>
        {providers.map((p) => (
          <label
            key={p.id}
            className="flex cursor-pointer items-start gap-3 rounded-md border border-line-strong p-3 has-[:checked]:border-primary has-[:checked]:bg-primary-soft"
          >
            <input
              type="radio"
              name="provider"
              value={p.id}
              defaultChecked={p.id === settings.provider}
              className="mt-1 accent-primary"
            />
            <span className="flex flex-col gap-0.5">
              <span className="text-sm font-medium">{p.label}</span>
              <span className="text-sm text-muted">{p.description}</span>
              {!p.configured && <span className="text-xs text-primary">{p.requiresEnv} is not set on the server.</span>}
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
          placeholder={defaultModel ? `Default: ${defaultModel}` : "Leave empty for the provider default"}
          className={inputClass}
        />
        <datalist id="ai-models">
          {SUGGESTED_AI_MODELS.map((m) => (
            <option key={m} value={m} />
          ))}
        </datalist>
        <span className="text-xs text-muted">Empty uses the AI_MODEL env var, then the provider default.</span>
      </label>

      <Button type="submit" className="self-start">
        Save
      </Button>
    </form>
  );
}
