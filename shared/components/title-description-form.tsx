import { Button } from "./button";
import { inputClass } from "../lib/styles";

export function TitleDescriptionForm({
  action,
  submitLabel,
  defaultTitle = "",
  defaultDescription = "",
}: {
  action: (formData: FormData) => void | Promise<void>;
  submitLabel: string;
  defaultTitle?: string;
  defaultDescription?: string;
}) {
  return (
    <form action={action} className="flex flex-col gap-3">
      <input name="title" required placeholder="Title" defaultValue={defaultTitle} className={inputClass} />
      <textarea
        name="description"
        rows={2}
        placeholder="Description (optional)"
        defaultValue={defaultDescription}
        className={inputClass}
      />
      <Button type="submit" className="self-start">
        {submitLabel}
      </Button>
    </form>
  );
}
