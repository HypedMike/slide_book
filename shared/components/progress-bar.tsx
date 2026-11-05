export function ProgressBar({
  value,
  max,
  label,
  tone = "primary",
  size = "sm",
}: {
  value: number;
  max: number;
  /** Accessible name of the bar. */
  label: string;
  tone?: "primary" | "link";
  size?: "xs" | "sm";
}) {
  const pct = max > 0 ? Math.min(100, Math.round((value / max) * 100)) : 0;
  return (
    <div
      role="progressbar"
      aria-label={label}
      aria-valuemin={0}
      aria-valuemax={max}
      aria-valuenow={value}
      className={`w-full rounded-full bg-line ${size === "xs" ? "h-1" : "h-1.5"}`}
    >
      <div
        className={`h-full rounded-full ${tone === "primary" ? "bg-primary" : "bg-link"}`}
        style={{ width: `${pct}%` }}
      />
    </div>
  );
}
