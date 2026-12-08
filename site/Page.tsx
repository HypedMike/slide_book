const REPO = "https://github.com/HypedMike/slide_book";
const DOWNLOAD = `${REPO}/releases/latest`;

const FEATURES = [
  "Choose a document, or drop it on the window.",
  "Pick the output: Markdown, text or JSON.",
  "Limit parsing to certain pages, such as 1-5,10.",
  "Open password-protected documents.",
  "Turn OCR on or off and set its language.",
  "Copy the result or save it to a file.",
];

const INSTALLERS = [
  { os: "macOS", files: ".dmg (aarch64 for Apple silicon, x64 for Intel)" },
  { os: "Windows", files: ".exe or .msi" },
  { os: "Linux", files: ".AppImage, .deb or .rpm" },
];

const BUILD_STEPS = `git clone ${REPO}.git
cd slide_book
cmake -B build
cmake --build build --target liteparse   # installs the lit command
cmake --build build                      # builds the app`;

export default function Page() {
  return (
    <>
      <main>
        <h1>Slide Book</h1>
        <p className="lead">
          A desktop app that turns documents into Markdown, plain text or JSON,
          using <a href="https://github.com/run-llama/liteparse">LiteParse</a> on
          your own computer.
        </p>
        <p>
          <a className="button" href={DOWNLOAD}>
            Download
          </a>
          <a href={REPO}>View the code on GitHub</a>
        </p>

        <h2>What it does</h2>
        <ul>
          {FEATURES.map((feature) => (
            <li key={feature}>{feature}</li>
          ))}
        </ul>
        <p>The app does not upload your documents: parsing runs locally.</p>

        <h2>Download</h2>
        <p>
          Get the installer for your system from the{" "}
          <a href={DOWNLOAD}>latest release</a>:
        </p>
        <ul>
          {INSTALLERS.map(({ os, files }) => (
            <li key={os}>
              <strong>{os}:</strong> {files}
            </li>
          ))}
        </ul>
        <p>
          The app also needs LiteParse's <code>lit</code> command, which is not
          included. If it is missing, the app offers to install it; that
          requires <a href="https://rustup.rs">Rust</a>,{" "}
          <a href="https://cmake.org">CMake</a> and a C++ compiler.
        </p>
        <p>
          The installers are not signed with a developer certificate, so macOS
          and Windows will warn you when you first open the app.
        </p>

        <h2>How it works</h2>
        <p>
          The interface is built with React, inside a{" "}
          <a href="https://tauri.app">Tauri</a> shell. When you press{" "}
          <strong>Parse</strong>, a small Rust backend runs LiteParse's{" "}
          <code>lit</code> command and shows what it returns.
        </p>

        <h2>Build it yourself</h2>
        <p>
          You need Rust, <a href="https://nodejs.org">Node.js</a>,{" "}
          <a href="https://pnpm.io">pnpm</a>, CMake, a C++ compiler and the{" "}
          <a href="https://tauri.app/start/prerequisites/">
            Tauri system dependencies
          </a>{" "}
          for your platform. Then run:
        </p>
        <pre>
          <code>{BUILD_STEPS}</code>
        </pre>
        <p>
          The finished app is in <code>src-tauri/target/release/bundle/</code>.
          Office documents and some image formats may also need LibreOffice or
          ImageMagick installed.
        </p>
      </main>
      <footer>
        <p>
          LiteParse is a separate open-source project, licensed under Apache 2.0.
        </p>
      </footer>
    </>
  );
}
