import "server-only";
import { DEFAULT_AI_PROVIDER, isAiProvider } from "@/shared/ai";
import { getDb, type Database } from "@/shared/db";
import type { AiSettings, ThemeSettings } from "../types";
import { DEFAULT_PRIMARY_COLOR, findPrimaryColor, PRIMARY_COLORS } from "./primary-colors";

const migrated = new WeakSet<Database>();

function db(): Database {
  const d = getDb();
  if (!migrated.has(d)) {
    d.exec("CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)");
    migrated.add(d);
  }
  return d;
}

function read(key: string): string | undefined {
  return db().get<{ value: string }>("SELECT value FROM settings WHERE key = ?", [key])?.value;
}

function write(key: string, value: string): void {
  db().run(
    "INSERT INTO settings (key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value",
    [key, value],
  );
}

/** Saved AI settings; falls back to the AI_PROVIDER env var, then the default provider. */
export function getAiSettings(): AiSettings {
  const saved = read("ai.provider");
  const envProvider = process.env.AI_PROVIDER;
  const provider =
    saved && isAiProvider(saved)
      ? saved
      : envProvider && isAiProvider(envProvider)
        ? envProvider
        : DEFAULT_AI_PROVIDER;
  return { provider, model: read("ai.model") ?? "" };
}

export function saveAiSettings(settings: AiSettings): void {
  if (!isAiProvider(settings.provider)) throw new Error(`Unknown AI provider "${settings.provider}"`);
  db().transaction(() => {
    write("ai.provider", settings.provider);
    write("ai.model", settings.model.trim());
  });
}

export function getThemeSettings(): ThemeSettings {
  const saved = read("theme.primary");
  return { primary: findPrimaryColor(saved ?? DEFAULT_PRIMARY_COLOR).id };
}

export function saveThemeSettings(settings: ThemeSettings): void {
  if (!PRIMARY_COLORS.some((c) => c.id === settings.primary)) {
    throw new Error(`Unknown primary color "${settings.primary}"`);
  }
  write("theme.primary", settings.primary);
}
