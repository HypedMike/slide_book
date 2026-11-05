"use server";
import { revalidatePath } from "next/cache";
import { clearAiLog } from "../lib/repository";

export async function clearAiLogAction(): Promise<void> {
  clearAiLog();
  revalidatePath("/settings/logs");
}
