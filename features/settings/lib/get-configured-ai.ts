import "server-only";
import { createAi, type AiProvider } from "@/shared/ai";
import { getAiSettings } from "./repository";

/** The AI provider currently selected in Settings. */
export function getConfiguredAi(): AiProvider {
  const { provider, model } = getAiSettings();
  return createAi({ provider, model });
}
