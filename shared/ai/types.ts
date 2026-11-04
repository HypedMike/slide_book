export interface GenerateOptions {
  /** System / instruction prompt. */
  system?: string;
  /** Provider-specific model name; falls back to the provider default. */
  model?: string;
  /** Abort the request. */
  signal?: AbortSignal;
}

/** Provider-agnostic AI interface. Features depend on this, never on a vendor. */
export interface AiProvider {
  /** Generate a text completion for `prompt`. */
  generate(prompt: string, options?: GenerateOptions): Promise<string>;
}
