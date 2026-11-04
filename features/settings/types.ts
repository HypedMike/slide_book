export interface AiSettings {
  /** Id of the selected AI provider. */
  provider: string;
  /** Optional model override; empty = provider default. */
  model: string;
}
