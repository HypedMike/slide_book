import { useEffect, useState } from "react";
import { invoke } from "@tauri-apps/api/core";
import { getCurrentWebview } from "@tauri-apps/api/webview";
import { open, save } from "@tauri-apps/plugin-dialog";
import "./App.css";

const EXTENSIONS = { text: "txt", markdown: "md", json: "json" };
type Format = keyof typeof EXTENSIONS;

function App() {
  // undefined while checking, null when `lit` is not available
  const [version, setVersion] = useState<string | null>();
  const [file, setFile] = useState("");
  const [format, setFormat] = useState<Format>("markdown");
  const [ocr, setOcr] = useState(true);
  const [ocrLanguage, setOcrLanguage] = useState("eng");
  const [targetPages, setTargetPages] = useState("");
  const [password, setPassword] = useState("");
  const [result, setResult] = useState<{ text: string; format: Format }>();
  const [busy, setBusy] = useState<"parse" | "install">();
  const [error, setError] = useState("");

  async function checkVersion() {
    setVersion(await invoke<string>("lit_version").catch(() => null));
  }

  useEffect(() => {
    checkVersion();
    const unlisten = getCurrentWebview().onDragDropEvent(({ payload }) => {
      if (payload.type === "drop" && payload.paths[0]) setFile(payload.paths[0]);
    });
    return () => {
      unlisten.then((stop) => stop());
    };
  }, []);

  async function run(task: "parse" | "install", action: () => Promise<void>) {
    setBusy(task);
    setError("");
    try {
      await action();
    } catch (e) {
      setError(String(e));
    } finally {
      setBusy(undefined);
    }
  }

  const install = () =>
    run("install", async () => {
      await invoke("install_liteparse");
      await checkVersion();
    });

  const parse = () =>
    run("parse", async () => {
      setResult(undefined);
      const options = { file, format, ocr, ocrLanguage, targetPages, password };
      const text = await invoke<string>("parse_document", { options });
      setResult({ text, format });
    });

  async function chooseFile() {
    const path = await open({ multiple: false, directory: false });
    if (path) setFile(path);
  }

  async function saveResult() {
    if (!result) return;
    const name = file.split(/[\\/]/).pop()!.replace(/\.[^.]*$/, "");
    const path = await save({
      defaultPath: `${name}.${EXTENSIONS[result.format]}`,
    });
    if (!path) return;
    await invoke("save_text", { path, contents: result.text }).catch((e) =>
      setError(String(e)),
    );
  }

  return (
    <main>
      <header>
        <h1>LiteParse</h1>
        <span>{version === undefined ? "Checking…" : version}</span>
      </header>

      {version === null && (
        <section className="notice">
          <p>
            The <code>lit</code> command was not found. Installing it needs Rust
            and CMake, and takes a few minutes.
          </p>
          <button onClick={install} disabled={!!busy}>
            {busy === "install" ? "Installing…" : "cargo install liteparse"}
          </button>
        </section>
      )}

      <form
        onSubmit={(e) => {
          e.preventDefault();
          parse();
        }}
      >
        <div className="file">
          <button type="button" onClick={chooseFile}>
            Choose file
          </button>
          <span>{file || "or drop a document on the window"}</span>
        </div>

        <div className="options">
          <label>
            Format
            <select
              value={format}
              onChange={(e) => setFormat(e.target.value as Format)}
            >
              <option value="markdown">Markdown</option>
              <option value="text">Text</option>
              <option value="json">JSON</option>
            </select>
          </label>
          <label>
            Pages
            <input
              value={targetPages}
              onChange={(e) => setTargetPages(e.target.value)}
              placeholder="all, or 1-5,10"
            />
          </label>
          <label>
            Password
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="if protected"
            />
          </label>
          <label className="check">
            <input
              type="checkbox"
              checked={ocr}
              onChange={(e) => setOcr(e.target.checked)}
            />
            OCR
          </label>
          <label>
            OCR language
            <input
              value={ocrLanguage}
              onChange={(e) => setOcrLanguage(e.target.value)}
              disabled={!ocr}
              placeholder="eng, ita…"
            />
          </label>
          <button type="submit" disabled={!file || !version || !!busy}>
            {busy === "parse" ? "Parsing…" : "Parse"}
          </button>
        </div>
      </form>

      {error && <pre className="error">{error}</pre>}

      {result && (
        <section className="result">
          <div>
            <button onClick={() => navigator.clipboard.writeText(result.text)}>
              Copy
            </button>
            <button onClick={saveResult}>Save…</button>
          </div>
          <textarea readOnly value={result.text} />
        </section>
      )}
    </main>
  );
}

export default App;
