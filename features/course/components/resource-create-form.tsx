"use client";

import { useRef, useState } from "react";
import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { createResource } from "../actions/resource-actions";
import type { ResourceKind } from "../types";

export function ResourceCreateForm({ lessonId }: { lessonId: string }) {
  const [kind, setKind] = useState<ResourceKind>("pdf");
  const [pending, setPending] = useState(false);
  const [error, setError] = useState("");
  const formRef = useRef<HTMLFormElement>(null);

  async function onSubmit(formData: FormData) {
    setPending(true);
    setError("");
    try {
      await createResource(lessonId, formData);
      formRef.current?.reset();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Failed to add resource");
    } finally {
      setPending(false);
    }
  }

  return (
    <form ref={formRef} action={onSubmit} className="flex flex-col gap-3">
      <div className="flex gap-2">
        <select
          name="kind"
          aria-label="Resource type"
          value={kind}
          onChange={(e) => setKind(e.target.value as ResourceKind)}
          className={`${inputClass} !w-auto`}
        >
          <option value="pdf">PDF</option>
          <option value="transcript">Transcript</option>
          <option value="note">Note</option>
          <option value="link">Link</option>
        </select>
        <input name="title" aria-label="Title" placeholder="Title (optional)" className={inputClass} />
      </div>
      {kind === "pdf" && (
        <input
          type="file"
          name="file"
          aria-label="PDF file"
          accept="application/pdf"
          required
          className="text-sm text-muted"
        />
      )}
      {(kind === "transcript" || kind === "note") && (
        <textarea
          name="content"
          aria-label="Text"
          rows={6}
          required
          placeholder={`Paste ${kind} text`}
          className={inputClass}
        />
      )}
      {kind === "link" && (
        <input name="url" aria-label="URL" type="url" required placeholder="https://…" className={inputClass} />
      )}
      {error && (
        <p role="alert" className="text-sm text-red-300">
          {error}
        </p>
      )}
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "Adding…" : "Add resource"}
      </Button>
    </form>
  );
}
