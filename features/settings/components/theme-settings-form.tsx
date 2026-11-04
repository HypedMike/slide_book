import { Button } from "@/shared/components/button";
import { saveThemeSettingsAction } from "../actions/save-theme-settings";
import { PRIMARY_COLORS } from "../lib/primary-colors";
import type { ThemeSettings } from "../types";

export function ThemeSettingsForm({ settings }: { settings: ThemeSettings }) {
  return (
    <form action={saveThemeSettingsAction} className="flex flex-col gap-4">
      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-medium">Primary color</legend>
        <div className="flex flex-wrap gap-4">
          {PRIMARY_COLORS.map((c) => (
            <label key={c.id} className="flex cursor-pointer flex-col items-center gap-1 text-xs">
              <input
                type="radio"
                name="primary"
                value={c.id}
                defaultChecked={c.id === settings.primary}
                className="peer sr-only"
              />
              <span
                style={{ backgroundColor: c.value }}
                className="size-9 rounded-full ring-offset-2 ring-offset-background peer-checked:ring-2 peer-checked:ring-foreground peer-focus-visible:ring-2"
              />
              {c.label}
            </label>
          ))}
        </div>
      </fieldset>
      <Button type="submit" className="self-start">
        Save color
      </Button>
    </form>
  );
}
