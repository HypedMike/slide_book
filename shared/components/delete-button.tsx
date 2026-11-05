"use client";

import { Button } from "./button";
import type { ButtonSize } from "../lib/styles";

export function DeleteButton({
  action,
  label = "Delete",
  confirmMessage = "Are you sure? This cannot be undone.",
  size = "md",
}: {
  action: () => void | Promise<void>;
  label?: string;
  confirmMessage?: string;
  size?: ButtonSize;
}) {
  return (
    <form
      action={action}
      onSubmit={(e) => {
        if (!confirm(confirmMessage)) e.preventDefault();
      }}
    >
      <Button type="submit" variant="danger" size={size}>
        {label}
      </Button>
    </form>
  );
}
