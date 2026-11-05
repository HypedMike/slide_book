import "server-only";
import { spawn } from "node:child_process";
import type { AiProvider, AiResult, GenerateOptions } from "./types";

export interface ClaudeCodeAiConfig {
  /** Path/name of the CLI binary. Default: "claude". */
  command?: string;
  /** Default model (e.g. "sonnet"). Default: CLI's own default. */
  model?: string;
  /** Kill the process after this many ms. Default: 5 minutes. */
  timeoutMs?: number;
}

/** AI provider that shells out to the Claude Code CLI in print mode (`claude -p`). */
export class ClaudeCodeAi implements AiProvider {
  constructor(private readonly config: ClaudeCodeAiConfig = {}) {}

  generate(prompt: string, options: GenerateOptions = {}): Promise<AiResult> {
    const { command = "claude", timeoutMs = 5 * 60_000 } = this.config;
    const model = options.model ?? this.config.model;

    const args = ["-p", "--output-format", "json"];
    if (model) args.push("--model", model);
    if (options.system) args.push("--system-prompt", options.system);

    return new Promise((resolve, reject) => {
      const child = spawn(/* turbopackIgnore: true */ command, args, {
        stdio: ["pipe", "pipe", "pipe"],
        signal: options.signal,
        timeout: timeoutMs,
      });

      let stdout = "";
      let stderr = "";
      child.stdout.setEncoding("utf8").on("data", (d) => (stdout += d));
      child.stderr.setEncoding("utf8").on("data", (d) => (stderr += d));

      child.on("error", (err) => reject(new Error(`Failed to run "${command}": ${err.message}`)));
      child.on("close", (code, sig) => {
        if (code === 0) {
          try {
            return resolve(parseCliOutput(stdout));
          } catch (err) {
            return reject(err);
          }
        }
        reject(new Error(`Claude CLI exited with ${code ?? sig}: ${(stderr || stdout).trim()}`));
      });

      // Prompt goes via stdin to avoid argv length limits and shell escaping.
      child.stdin.on("error", () => {});
      child.stdin.end(prompt);
    });
  }
}

interface CliJson {
  result?: string;
  is_error?: boolean;
  usage?: {
    input_tokens?: number;
    output_tokens?: number;
    cache_creation_input_tokens?: number;
    cache_read_input_tokens?: number;
  };
  modelUsage?: Record<string, unknown>;
}

/** Parses `claude -p --output-format json` output into text + token usage. */
function parseCliOutput(stdout: string): AiResult {
  let data: CliJson;
  try {
    data = JSON.parse(stdout) as CliJson;
  } catch {
    // Unexpected format: still return whatever text we got, just without usage.
    return { text: stdout.trim() };
  }
  if (data.is_error) throw new Error(`Claude CLI error: ${data.result ?? "unknown error"}`);
  const u = data.usage;
  return {
    text: (data.result ?? "").trim(),
    model: data.modelUsage ? Object.keys(data.modelUsage).join(", ") || undefined : undefined,
    usage: u && {
      inputTokens: (u.input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0) + (u.cache_read_input_tokens ?? 0),
      outputTokens: u.output_tokens ?? 0,
    },
  };
}
