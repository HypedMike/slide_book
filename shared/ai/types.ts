export interface GenerateOptions {
  /** System / instruction prompt. */
  system?: string;
  /** Provider-specific model name; falls back to the provider default. */
  model?: string;
  /** Abort the request. */
  signal?: AbortSignal;
}

export interface AiUsage {
  /** Prompt tokens, including any cached prompt tokens. */
  inputTokens: number;
  /** Generated tokens, including reasoning tokens when the provider reports them. */
  outputTokens: number;
}

export interface AiResult {
  text: string;
  /** Token usage, when the provider reports it. */
  usage?: AiUsage;
  /** Model that actually served the request, when the provider reports it. */
  model?: string;
}

/** Provider-agnostic AI interface. Features depend on this, never on a vendor. */
export interface AiProvider {
  /** Generate a text completion for `prompt`. */
  generate(prompt: string, options?: GenerateOptions): Promise<AiResult>;
}
