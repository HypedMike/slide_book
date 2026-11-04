import "server-only";
import { spawn } from "node:child_process";
import type { AiProvider, GenerateOptions } from "./types";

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

  generate(prompt: string, options: GenerateOptions = {}): Promise<string> {
    const { command = "claude", timeoutMs = 5 * 60_000 } = this.config;
    const model = options.model ?? this.config.model;

    const args = ["-p", "--output-format", "text"];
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

      child.on("error", (err) =>
        reject(new Error(`Failed to run "${command}": ${err.message}`)),
      );
      child.on("close", (code, sig) => {
        if (code === 0) return resolve(stdout.trim());
        reject(
          new Error(
            `Claude CLI exited with ${code ?? sig}: ${(stderr || stdout).trim()}`,
          ),
        );
      });

      // Prompt goes via stdin to avoid argv length limits and shell escaping.
      child.stdin.on("error", () => {});
      child.stdin.end(prompt);
    });
  }
}
