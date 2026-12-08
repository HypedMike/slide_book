# Slide Book

[![Pages](https://github.com/HypedMike/slide_book/actions/workflows/pages.yml/badge.svg)](https://github.com/HypedMike/slide_book/actions/workflows/pages.yml)

A desktop app that turns documents into Markdown, plain text or JSON, using [LiteParse](https://github.com/run-llama/liteparse) on your own computer. It is built with Tauri, React and TypeScript.

[Project page](https://hypedmike.github.io/slide_book/) · [Download](https://github.com/HypedMike/slide_book/releases/latest)

## Features

- Choose a document, or drop it on the window
- Output as Markdown, text or JSON
- Parse only certain pages, such as `1-5,10`
- Open password-protected documents
- Turn OCR on or off and set its language
- Copy the result or save it to a file

## Install

Get the installer for your system from the [latest release](https://github.com/HypedMike/slide_book/releases/latest). The installers are not signed with a developer certificate, so macOS and Windows will warn you when you first open the app.

LiteParse is included, so there is nothing else to install. OCR in English (`eng`) and Italian (`ita`) works offline; for another language, its data is downloaded the first time you use it. Office documents and some image formats may also need LibreOffice or ImageMagick.

## Development

You need Rust, Node.js, [pnpm](https://pnpm.io), CMake, a C++ compiler and the [Tauri system dependencies](https://tauri.app/start/prerequisites/) for your platform.

```sh
cmake -B build                            # configure, once
cmake --build build --target dev          # run in development mode
cmake --build build                       # build the app
```

The built app is in `src-tauri/target/release/bundle/`.

Before `dev` and `build`, `scripts/prepare-lit.mjs` compiles `lit` and collects PDFium and the OCR data to ship with the app. The first run takes several minutes. To update LiteParse or change the offline languages, edit the constants at the top of that script.

| Path         | Contents                           |
| ------------ | ---------------------------------- |
| `src/`       | App interface (React)              |
| `src-tauri/` | Rust backend that runs `lit`       |
| `scripts/`   | Prepares the bundled `lit`         |
| `site/`      | Project page published on GitHub Pages |

To work on the project page, run `pnpm site:dev`.

### Tests

```sh
pnpm test         # interface tests (Vitest)
pnpm test:rust    # backend tests, including the bundled lit
```

## Releasing

1. Set `version` in `src-tauri/tauri.conf.json`, then commit and push.
2. Push a matching tag, for example `git tag v0.1.0 && git push origin v0.1.0`.
3. Wait for the builds to finish, then publish the draft release on GitHub.

The project page is deployed automatically when changes to it reach `main`.
