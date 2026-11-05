export const inputClass =
  "w-full rounded-[10px] border border-line-strong bg-surface px-3.5 py-2.5 text-sm text-fg outline-none placeholder:text-muted focus:border-primary";

export type ButtonVariant = "primary" | "secondary" | "ghost" | "danger";
export type ButtonSize = "md" | "lg" | "sm";

const variants: Record<ButtonVariant, string> = {
  primary: "bg-primary font-semibold text-primary-foreground hover:brightness-110",
  secondary: "border border-line-strong text-fg hover:bg-raised",
  ghost: "text-muted hover:bg-raised hover:text-fg",
  danger: "border border-red-400/40 text-red-300 hover:bg-red-500/10",
};

const sizes: Record<ButtonSize, string> = {
  sm: "h-8 px-3 text-xs",
  md: "h-10 px-4 text-sm",
  lg: "h-11 px-5 text-sm",
};

/** Class names for anything styled like a button (`<button>`, `<Link>`, `<a>`). */
export function buttonClass(variant: ButtonVariant = "primary", size: ButtonSize = "md", extra = ""): string {
  return `inline-flex cursor-pointer items-center justify-center gap-2 rounded-[10px] font-medium no-underline disabled:cursor-not-allowed disabled:opacity-50 ${sizes[size]} ${variants[variant]} ${extra}`;
}
