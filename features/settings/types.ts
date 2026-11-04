export interface AiSettings {
  /** Id of the selected AI provider. */
  provider: string;
  /** Optional model override; empty = provider default. */
  model: string;
}

export interface PrimaryColor {
  id: string;
  label: string;
  /** Hex color used for primary buttons and accents. */
  value: string;
  /** Hex color for text/icons drawn on top of `value`. */
  contrast: string;
}

export interface ThemeSettings {
  /** Id of the selected primary color preset. */
  primary: string;
}
