import { Button } from "@/shared/components/button";
import { Dialog } from "@/shared/components/dialog";
import { DeleteButton } from "@/shared/components/delete-button";
import { inputClass } from "@/shared/lib/styles";
import { deleteResource, updateResource } from "../actions/resource-actions";
import type { Resource } from "../types";

export function ResourceItem({ resource }: { resource: Resource }) {
  const editable = resource.kind === "transcript" || resource.kind === "note";
  return (
    <li className="flex flex-col gap-2 rounded-lg border border-zinc-200 p-4 dark:border-zinc-700">
      <div className="flex items-center justify-between gap-4">
        <div className="min-w-0">
          <span className="mr-2 rounded bg-zinc-100 px-1.5 py-0.5 text-xs uppercase dark:bg-zinc-700">
            {resource.kind}
          </span>
          <span className="font-medium">{resource.title}</span>
          {resource.kind === "pdf" && (
            <a
              href={`/api/resources/${resource.id}/file`}
              target="_blank"
              rel="noopener noreferrer"
              className="ml-3 text-sm underline"
            >
              Open
            </a>
          )}
          {resource.kind === "link" && (
            <a href={resource.url} target="_blank" rel="noopener noreferrer" className="ml-3 text-sm underline">
              {resource.url}
            </a>
          )}
        </div>
        <DeleteButton action={deleteResource.bind(null, resource.id)} confirmMessage={`Delete "${resource.title}"?`} />
      </div>
      {resource.content && (
        <p className="line-clamp-3 whitespace-pre-wrap text-sm text-zinc-600 dark:text-zinc-400">
          {resource.content}
        </p>
      )}
      {resource.kind === "pdf" && !resource.content && (
        <p className="text-sm text-amber-600">No text could be extracted (scanned PDF?). It won&apos;t be used for generation.</p>
      )}
      <Dialog trigger="Edit" title="Edit resource">
        <form action={updateResource.bind(null, resource.id)} className="flex flex-col gap-3">
          <input name="title" defaultValue={resource.title} required className={inputClass} />
          {editable && <textarea name="content" rows={8} defaultValue={resource.content} className={inputClass} />}
          {resource.kind === "link" && <input name="url" type="url" defaultValue={resource.url} className={inputClass} />}
          <Button type="submit" className="self-start">Save</Button>
        </form>
      </Dialog>
    </li>
  );
}
