// Builds `lit` and collects what it needs at run time, so the app can ship them:
//   src-tauri/binaries/slide-book-lit-<target>   the program (Tauri sidecar)
//   src-tauri/resources/lit/                     PDFium, OCR data and licenses
// Run by Tauri before `dev` and `build`. Needs Rust, CMake and a C++ compiler.
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import * as fs from "node:fs";
import { join } from "node:path";
import process from "node:process";

const LITEPARSE_VERSION = "2.23.0";
const TESSDATA_URL =
  "https://github.com/tesseract-ocr/tessdata_best/raw/4.1.0";
// Languages that work offline, with the SHA-256 of each file.
const LANGUAGES = {
  eng: "8280aed0782fe27257a68ea10fe7ef324ca0f8d85bd2fd145d1c2b560bcb66ba",
  ita: "8df9c89176fb93f56bf4b2d4ede04c01c1f31d4b7697fbd76cc336df700f3f38",
};

const tauri = join(import.meta.dirname, "..", "src-tauri");
const target =
  process.env.TAURI_ENV_TARGET_TRIPLE ||
  execFileSync("rustc", ["-vV"], { encoding: "utf8" }).match(/host: (\S+)/)[1];
const exe = target.includes("windows") ? ".exe" : "";
const work = join(tauri, "target", "lit", target);
const cache = join(work, "cache");
const resources = join(tauri, "resources", "lit");

// The build downloads PDFium into XDG_CACHE_HOME. Keep it with the binary, and
// force a rebuild if the cache was removed, so the two always match.
const force = fs.existsSync(join(cache, "pdfium-rs")) ? [] : ["--force"];
execFileSync(
  "cargo",
  [
    "install",
    "liteparse",
    `--version=${LITEPARSE_VERSION}`,
    "--locked",
    `--target=${target}`,
    `--root=${work}`,
    `--target-dir=${join(work, "build")}`,
    ...force,
  ],
  { stdio: "inherit", env: { ...process.env, XDG_CACHE_HOME: cache } },
);

fs.mkdirSync(join(tauri, "binaries"), { recursive: true });
fs.copyFileSync(
  join(work, "bin", `lit${exe}`),
  join(tauri, "binaries", `slide-book-lit-${target}${exe}`),
);

// <cache>/pdfium-rs/<release>/<platform>/
const onlyChild = (dir) => {
  const [child, ...others] = fs.readdirSync(dir);
  if (!child || others.length) throw new Error(`Expected one entry in ${dir}`);
  return join(dir, child);
};
const pdfium = onlyChild(onlyChild(join(cache, "pdfium-rs")));
const library = target.includes("windows")
  ? join("bin", "pdfium.dll")
  : join("lib", target.includes("apple") ? "libpdfium.dylib" : "libpdfium.so");

fs.rmSync(join(resources, "licenses"), { recursive: true, force: true });
fs.mkdirSync(join(resources, "tessdata"), { recursive: true });
fs.copyFileSync(
  join(pdfium, library),
  join(resources, library.split(/[\\/]/).pop()),
);
fs.cpSync(join(pdfium, "licenses"), join(resources, "licenses"), {
  recursive: true,
});
fs.copyFileSync(
  join(import.meta.dirname, "third-party-notices.txt"),
  join(resources, "licenses", "NOTICES.txt"),
);
fs.copyFileSync(
  join(import.meta.dirname, "apache-2.0.txt"),
  join(resources, "licenses", "apache-2.0.txt"),
);

for (const [language, expected] of Object.entries(LANGUAGES)) {
  const path = join(resources, "tessdata", `${language}.traineddata`);
  const sha256 = (data) => createHash("sha256").update(data).digest("hex");
  if (fs.existsSync(path) && sha256(fs.readFileSync(path)) === expected) {
    continue;
  }
  const url = `${TESSDATA_URL}/${language}.traineddata`;
  console.log(`Downloading ${url}`);
  const response = await fetch(url);
  if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
  const data = Buffer.from(await response.arrayBuffer());
  if (sha256(data) !== expected) throw new Error(`${url}: checksum mismatch`);
  fs.writeFileSync(path, data);
}
