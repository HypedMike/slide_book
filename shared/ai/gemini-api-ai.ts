import "server-only";
import { GoogleGenAI } from "@google/genai";
import type { AiProvider, AiResult, GenerateOptions } from "./types";

export interface GeminiApiAiConfig {
  /** API key. Default: GEMINI_API_KEY (or GOOGLE_API_KEY) env var. */
  apiKey?: string;
  /** Default model id. */
  model?: string;
  /** Max output tokens. Default: 16000. */
  maxTokens?: number;
}

export const GEMINI_DEFAULT_MODEL = "gemini-2.5-pro";

/** AI provider that calls the Gemini API through the official `@google/genai` SDK. */
export class GeminiApiAi implements AiProvider {
  constructor(private readonly config: GeminiApiAiConfig = {}) {}

  async generate(prompt: string, options: GenerateOptions = {}): Promise<AiResult> {
    const apiKey = this.config.apiKey ?? process.env.GEMINI_API_KEY ?? process.env.GOOGLE_API_KEY;
    if (!apiKey) {
      throw new Error("GEMINI_API_KEY is not set. Add it to .env.local or pick another AI provider in Settings.");
    }

    const ai = new GoogleGenAI({ apiKey });
    const response = await ai.models.generateContent({
      model: options.model ?? this.config.model ?? GEMINI_DEFAULT_MODEL,
      contents: prompt,
      config: {
        ...(options.system ? { systemInstruction: options.system } : {}),
        maxOutputTokens: this.config.maxTokens ?? 16_000,
        abortSignal: options.signal,
      },
    });

    const text = response.text?.trim();
    if (!text) throw new Error("Gemini API returned no text");
    const u = response.usageMetadata;
    return {
      text,
      model: response.modelVersion,
      usage: u && {
        inputTokens: u.promptTokenCount ?? 0,
        outputTokens: (u.candidatesTokenCount ?? 0) + (u.thoughtsTokenCount ?? 0),
      },
    };
  }
}
