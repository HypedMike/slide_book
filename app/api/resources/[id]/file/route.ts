import { getResourceFileResponse } from "@/features/course";

export async function GET(_req: Request, ctx: { params: Promise<{ id: string }> }) {
  const { id } = await ctx.params;
  return getResourceFileResponse(id);
}
