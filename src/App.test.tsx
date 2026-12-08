// @vitest-environment jsdom
import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
} from "@testing-library/react";
import { afterEach, beforeEach, expect, test, vi } from "vitest";
import App from "./App";

type Drop = (event: { payload: { type: string; paths: string[] } }) => void;

const mocks = vi.hoisted(() => ({
  invoke: vi.fn(),
  open: vi.fn(),
  save: vi.fn(),
  drop: undefined as Drop | undefined,
}));

vi.mock("@tauri-apps/api/core", () => ({ invoke: mocks.invoke }));
vi.mock("@tauri-apps/plugin-dialog", () => ({
  open: mocks.open,
  save: mocks.save,
}));
vi.mock("@tauri-apps/api/webview", () => ({
  getCurrentWebview: () => ({
    onDragDropEvent: async (handler: Drop) => {
      mocks.drop = handler;
      return () => {};
    },
  }),
}));

// What each Rust command does in a test; replaced where a test needs it.
let commands: Record<string, () => Promise<unknown>>;

beforeEach(() => {
  commands = {
    lit_version: async () => "lit 1.0.0",
    parse_document: async () => "# Parsed",
    save_text: async () => undefined,
  };
  mocks.invoke.mockImplementation((command: string) => commands[command]());
});

afterEach(() => {
  cleanup();
  vi.resetAllMocks();
});

const button = (name: string) =>
  screen.getByRole("button", { name }) as HTMLButtonElement;

async function renderWithFile(path = "/docs/report.pdf") {
  render(<App />);
  await screen.findByText("lit 1.0.0");
  mocks.open.mockResolvedValue(path);
  fireEvent.click(button("Choose file"));
  await screen.findByText(path);
}

test("cannot parse before a file is chosen", async () => {
  render(<App />);
  await screen.findByText("lit 1.0.0");
  expect(button("Parse").disabled).toBe(true);
});

test("accepts a dropped file", async () => {
  render(<App />);
  await screen.findByText("lit 1.0.0");
  act(() => mocks.drop!({ payload: { type: "drop", paths: ["/a/b.pdf"] } }));
  expect(screen.getByText("/a/b.pdf")).toBeTruthy();
  expect(button("Parse").disabled).toBe(false);
});

test("sends the chosen options and shows the result", async () => {
  await renderWithFile();
  fireEvent.change(screen.getByLabelText("Format"), {
    target: { value: "json" },
  });
  fireEvent.change(screen.getByLabelText("Pages"), {
    target: { value: "1-3" },
  });
  fireEvent.change(screen.getByLabelText("OCR language"), {
    target: { value: "ita" },
  });
  fireEvent.click(button("Parse"));

  expect(await screen.findByDisplayValue("# Parsed")).toBeTruthy();
  expect(mocks.invoke).toHaveBeenCalledWith("parse_document", {
    options: {
      file: "/docs/report.pdf",
      format: "json",
      ocr: true,
      ocrLanguage: "ita",
      targetPages: "1-3",
      password: "",
    },
  });
});

test("disables the language field when OCR is off", async () => {
  await renderWithFile();
  fireEvent.click(screen.getByLabelText("OCR"));
  const language = screen.getByLabelText("OCR language") as HTMLInputElement;
  expect(language.disabled).toBe(true);
});

test("shows a parsing error and allows another try", async () => {
  commands.parse_document = () => Promise.reject("wrong password");
  await renderWithFile();
  fireEvent.click(button("Parse"));

  expect(await screen.findByText("wrong password")).toBeTruthy();
  expect(button("Parse").disabled).toBe(false);
});

test("saves under the document's name with the format's extension", async () => {
  await renderWithFile("C:\\docs\\my.report.pdf");
  fireEvent.click(button("Parse"));
  await screen.findByDisplayValue("# Parsed");
  mocks.save.mockResolvedValue("/out/my.report.md");
  fireEvent.click(button("Save…"));

  await vi.waitFor(() =>
    expect(mocks.invoke).toHaveBeenCalledWith("save_text", {
      path: "/out/my.report.md",
      contents: "# Parsed",
    }),
  );
  expect(mocks.save).toHaveBeenCalledWith({ defaultPath: "my.report.md" });
});

test("reports when the bundled lit cannot start", async () => {
  commands.lit_version = () => Promise.reject("Could not run lit");
  render(<App />);

  expect(await screen.findByText(/could not start/)).toBeTruthy();
  expect(screen.getByText("Could not run lit")).toBeTruthy();
});
