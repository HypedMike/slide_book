import "server-only";
import { getResource } from "./repository";
import { readUpload } from "./storage";

export async function getResourceFileResponse(resourceId: string): Promise<Response> {
  const res = getResource(resourceId);
  if (!res || !res.filePath) return new Response("Not found", { status: 404 });
  try {
    const bytes = await readUpload(res.filePath);
    const name = encodeURIComponent(res.title.replace(/\.pdf$/i, "") + ".pdf");
    return new Response(new Uint8Array(bytes), {
      headers: {
        "Content-Type": "application/pdf",
        "Content-Disposition": `inline; filename*=UTF-8''${name}`,
      },
    });
  } catch {
    return new Response("Not found", { status: 404 });
  }
}
