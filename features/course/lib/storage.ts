import "server-only";
import { mkdir, readFile, unlink, writeFile } from "node:fs/promises";
import { join } from "node:path";

const UPLOAD_DIR = process.env.UPLOAD_DIR ?? join(/* turbopackIgnore: true */ process.cwd(), "data", "uploads");

export async function saveUpload(bytes: Uint8Array, ext: string): Promise<string> {
  await mkdir(UPLOAD_DIR, { recursive: true });
  const path = join(/* turbopackIgnore: true */ UPLOAD_DIR, `${crypto.randomUUID()}.${ext}`);
  await writeFile(path, bytes);
  return path;
}

export function readUpload(path: string): Promise<Buffer> {
  return readFile(path);
}

export async function deleteUploads(paths: string[]): Promise<void> {
  await Promise.all(paths.filter(Boolean).map((p) => unlink(p).catch(() => {})));
}
