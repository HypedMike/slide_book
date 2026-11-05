import "server-only";
import { AnthropicApiAi, ANTHROPIC_DEFAULT_MODEL } from "./anthropic-api-ai";
import { ClaudeCodeAi } from "./claude-code-ai";
import { GeminiApiAi, GEMINI_DEFAULT_MODEL } from "./gemini-api-ai";
import type { AiProvider } from "./types";

export type { AiProvider, AiResult, AiUsage, GenerateOptions } from "./types";

export interface AiProviderInfo {
  id: string;
  label: string;
  description: string;
  /** Model used when none is configured; undefined = the provider's own default. */
  defaultModel?: string;
  /** Env var that must be set for this provider to work, if any. */
  requiresEnv?: string;
}

export interface AiSelection {
  provider: string;
  /** Overrides the provider's default model. */
  model?: string;
}

interface Registration extends AiProviderInfo {
  create: (model?: string) => AiProvider;
}

/** Register new implementations here; they automatically show up in Settings. */
const registry: Registration[] = [
  {
    id: "claude-code",
    label: "Claude Code CLI",
    description: "Runs the local `claude` CLI in print mode. Uses your Claude Code login; no API key needed.",
    create: (model) =>
      new ClaudeCodeAi({ command: process.env.CLAUDE_CLI_PATH, model: model ?? process.env.CLAUDE_MODEL }),
  },
  {
    id: "anthropic-api",
    label: "Anthropic API",
    description: "Calls the Anthropic Messages API directly. Requires ANTHROPIC_API_KEY on the server.",
    defaultModel: ANTHROPIC_DEFAULT_MODEL,
    requiresEnv: "ANTHROPIC_API_KEY",
    create: (model) => new AnthropicApiAi({ model }),
  },
  {
    id: "gemini-api",
    label: "Gemini API",
    description: "Calls the Google Gemini API through the official SDK. Requires GEMINI_API_KEY on the server.",
    defaultModel: GEMINI_DEFAULT_MODEL,
    requiresEnv: "GEMINI_API_KEY",
    create: (model) => new GeminiApiAi({ model }),
  },
];

export const DEFAULT_AI_PROVIDER = "claude-code";

/** Model ids offered as suggestions in Settings (any model id/alias can still be typed). */
export const SUGGESTED_AI_MODELS = [
  "claude-fable-5-1",
  "claude-opus-5-5",
  "claude-sonnet-5-5",
  "claude-haiku-5-5",
  "gemini-2.5-pro",
  "gemini-2.5-flash",
];

/**
 * Model used when none is chosen in Settings: the AI_MODEL env var, else the
 * provider's own default (undefined = let the provider decide).
 */
export function getDefaultAiModel(providerId: string): string | undefined {
  return (
    process.env.AI_MODEL?.trim() ||
    (providerId === "claude-code" ? process.env.CLAUDE_MODEL?.trim() : undefined) ||
    registry.find((p) => p.id === providerId)?.defaultModel
  );
}

/** Metadata for every registered provider (safe to render in UI). */
export function listAiProviders(): (AiProviderInfo & { configured: boolean })[] {
  return registry.map((p) => ({
    id: p.id,
    label: p.label,
    description: p.description,
    defaultModel: p.defaultModel,
    requiresEnv: p.requiresEnv,
    configured: !p.requiresEnv || Boolean(process.env[p.requiresEnv]),
  }));
}

export function isAiProvider(id: string): boolean {
  return registry.some((p) => p.id === id);
}

/** Build the AI provider for `selection`. Throws on an unknown provider id. */
export function createAi(selection: AiSelection): AiProvider {
  const reg = registry.find((p) => p.id === selection.provider);
  if (!reg) {
    throw new Error(`Unknown AI provider "${selection.provider}". Available: ${registry.map((p) => p.id).join(", ")}`);
  }
  // Precedence: Settings model > AI_MODEL env > provider-specific default.
  return reg.create(selection.model?.trim() || process.env.AI_MODEL?.trim() || undefined);
}
