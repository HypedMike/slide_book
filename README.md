# slide_book

![slide_book](./images/screen1.png)

slide_book turns your course material into study lessons. Organise courses
and lessons, upload resources (PDFs, images, links), and an AI model
elaborates each one into a structured summary and interactive exercises,
next to a preview of the original resource.

## Features

- **Courses and lessons** to organise your material.
- **Resources**: upload PDFs and images or add links to a lesson.
- **AI elaboration**: each resource gets a generated summary and
  questions, with progress, stop and continue controls.
- **Resource workspace**: Summary, Questions and Preview tabs for the
  selected resource.
- **Bring your own model**: OpenAI, Anthropic Claude, Google Gemini, or the
  local Claude Code CLI.
- **Local-first storage**: SQLite on desktop/mobile, IndexedDB on the web.
- **Light and dark themes.**

## Getting started

Requirements: [Flutter](https://docs.flutter.dev/get-started/install) with
Dart SDK `^3.12.2`.

```sh
flutter pub get
flutter run -d macos     # or: windows, linux, ios, android
./run.sh                 # web: Chrome on port 8080
```

### Configuring the AI provider

Open **Settings** in the app, pick a provider, paste its API key and save.
The Claude Code option needs no key but requires the `claude` CLI to be
installed and signed in on the machine running the app.

## Project structure

Code lives under `lib/internals/`, grouped by domain:

| Folder      | Contents                                                        |
| ----------- | --------------------------------------------------------------- |
| `ai/`       | Provider interface and OpenAI, Anthropic, Gemini, Claude Code implementations |
| `course/`   | Courses, lessons, resources, elaboration, and their views       |
| `settings/` | Provider, generation and appearance preferences                 |
| `user/`     | User model and state                                            |
| `database/` | SQLite and IndexedDB backends behind one `AppDatabase` interface |
| `storage/`  | Key-value local storage                                         |
| `shared/`   | Design-system components, theme, layout                         |

Each domain is split into `views/`, `components/`, `models/`,
`repositories/` and `stores/` (Riverpod). See [CLAUDE.md](./CLAUDE.md) for
the component file conventions.

## Development

```sh
flutter analyze
flutter test
```
