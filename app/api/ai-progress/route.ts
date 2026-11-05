import { connection } from "next/server";
import { getRunProgress } from "@/features/ai-log";

export async function GET(request: Request) {
  await connection();
  const runId = new URL(request.url).searchParams.get("runId") ?? "";
  return Response.json(getRunProgress(runId));
}
