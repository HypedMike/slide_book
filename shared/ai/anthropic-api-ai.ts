import "server-only";
import type { AiProvider, AiResult, GenerateOptions } from "./types";

export interface AnthropicApiAiConfig {
  /** API key. Default: ANTHROPIC_API_KEY env var. */
  apiKey?: string;
  /** Default model id. */
  model?: string;
  /** Max output tokens. Default: 16000. */
  maxTokens?: number;
}

export const ANTHROPIC_DEFAULT_MODEL = "claude-sonnet-5-5";

/** AI provider that calls the Anthropic Messages API directly over HTTP. */
export class AnthropicApiAi implements AiProvider {
  constructor(private readonly config: AnthropicApiAiConfig = {}) {}

  async generate(prompt: string, options: GenerateOptions = {}): Promise<AiResult> {
    const apiKey = this.config.apiKey ?? process.env.ANTHROPIC_API_KEY;
    if (!apiKey) {
      throw new Error("ANTHROPIC_API_KEY is not set. Add it to .env.local or pick another AI provider in Settings.");
    }

    const res = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      signal: options.signal,
      headers: {
        "content-type": "application/json",
        "x-api-key": apiKey,
        "anthropic-version": "2023-06-01",
      },
      body: JSON.stringify({
        model: options.model ?? this.config.model ?? ANTHROPIC_DEFAULT_MODEL,
        max_tokens: this.config.maxTokens ?? 16_000,
        ...(options.system ? { system: options.system } : {}),
        messages: [{ role: "user", content: prompt }],
      }),
    });

    if (!res.ok) {
      throw new Error(`Anthropic API error ${res.status}: ${(await res.text()).slice(0, 500)}`);
    }
    const data = (await res.json()) as {
      content?: { type: string; text?: string }[];
      model?: string;
      usage?: {
        input_tokens?: number;
        output_tokens?: number;
        cache_creation_input_tokens?: number;
        cache_read_input_tokens?: number;
      };
    };
    const text = (data.content ?? [])
      .filter((b) => b.type === "text")
      .map((b) => b.text ?? "")
      .join("")
      .trim();
    if (!text) throw new Error("Anthropic API returned no text");
    const u = data.usage;
    return {
      text,
      model: data.model,
      usage: u && {
        inputTokens: (u.input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0) + (u.cache_read_input_tokens ?? 0),
        outputTokens: u.output_tokens ?? 0,
      },
    };
  }
}
