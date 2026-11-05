import { Dialog } from "@/shared/components/dialog";
import { DeleteButton } from "@/shared/components/delete-button";
import { Button } from "@/shared/components/button";
import { inputClass } from "@/shared/lib/styles";
import { deleteResource, updateResource } from "../actions/resource-actions";
import type { Resource } from "../types";

const linkClass = "text-link no-underline hover:underline";

export function ResourceItem({ resource }: { resource: Resource }) {
  const editable = resource.kind === "transcript" || resource.kind === "note";
  return (
    <li className="flex flex-col gap-2.5 rounded-xl border border-line bg-surface p-3.5">
      <div className="flex items-center gap-2.5">
        <span className="rounded-[5px] bg-line px-1.5 py-0.5 font-mono text-[11px] font-medium uppercase">
          {resource.kind}
        </span>
        <span className="min-w-0 flex-1 truncate text-sm font-medium">{resource.title}</span>
      </div>
      {resource.content && (
        <p className="line-clamp-2 whitespace-pre-wrap text-[13px] text-muted">{resource.content}</p>
      )}
      {resource.kind === "pdf" && !resource.content && (
        <p className="text-[13px] text-primary">
          No text could be extracted (scanned PDF?). It won&apos;t be used for generation.
        </p>
      )}
      <div className="flex flex-wrap items-center gap-3.5 text-[13px]">
        {resource.kind === "pdf" && (
          <a
            href={`/api/resources/${resource.id}/file`}
            target="_blank"
            rel="noopener noreferrer"
            className={linkClass}
          >
            Open
          </a>
        )}
        {resource.kind === "link" && (
          <a href={resource.url} target="_blank" rel="noopener noreferrer" className={linkClass}>
            Open link
          </a>
        )}
        <Dialog trigger="Edit" title="Edit resource" triggerClassName="cursor-pointer text-muted hover:text-fg">
          <form action={updateResource.bind(null, resource.id)} className="flex flex-col gap-3">
            <input name="title" aria-label="Title" defaultValue={resource.title} required className={inputClass} />
            {editable && (
              <textarea
                name="content"
                aria-label="Content"
                rows={8}
                defaultValue={resource.content}
                className={inputClass}
              />
            )}
            {resource.kind === "link" && (
              <input name="url" aria-label="URL" type="url" defaultValue={resource.url} className={inputClass} />
            )}
            <Button type="submit" className="self-start">
              Save
            </Button>
          </form>
        </Dialog>
        <span className="ml-auto">
          <DeleteButton
            size="sm"
            action={deleteResource.bind(null, resource.id)}
            confirmMessage={`Delete "${resource.title}"?`}
          />
        </span>
      </div>
    </li>
  );
}
