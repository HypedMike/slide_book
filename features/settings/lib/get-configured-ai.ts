import "server-only";
import { startAiCall } from "@/features/ai-log";
import { createAi, getDefaultAiModel } from "@/shared/ai";
import { getAiSettings } from "./repository";

/** The text-generating AI currently selected in Settings; every call is recorded in the AI log. */
export interface ConfiguredAi {
  generate(prompt: string, options?: { system?: string }): Promise<string>;
}

export interface AiCallContext {
  /** Extra context for the log, e.g. a lesson title. */
  detail?: string;
  /** Groups calls belonging to one user action so their progress can be followed live. */
  runId?: string;
}

/**
 * The AI provider currently selected in Settings.
 * @param operation what the calls are for (shown in the AI log), e.g. "Check answer"
 */
export function getConfiguredAi(operation: string, { detail = "", runId = "" }: AiCallContext = {}): ConfiguredAi {
  const { provider, model } = getAiSettings();
  const ai = createAi({ provider, model });
  const configuredModel = model.trim() || getDefaultAiModel(provider) || "";

  return {
    async generate(prompt, options) {
      const started = Date.now();
      const finish = startAiCall({ operation, detail, provider, model: configuredModel, runId });
      try {
        const result = await ai.generate(prompt, options);
        finish({
          model: result.model || configuredModel,
          inputTokens: result.usage?.inputTokens ?? null,
          outputTokens: result.usage?.outputTokens ?? null,
          durationMs: Date.now() - started,
          error: "",
        });
        return result.text;
      } catch (err) {
        finish({
          model: configuredModel,
          inputTokens: null,
          outputTokens: null,
          durationMs: Date.now() - started,
          error: (err instanceof Error ? err.message : String(err)).slice(0, 300) || "Failed",
        });
        throw err;
      }
    },
  };
}
