import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;

import '../models/ai_cancellation.dart';
import '../models/ai_message.dart';
import 'ai_provider.dart';

/// Talks to a locally installed Claude Code CLI in headless mode
/// (`claude -p --output-format json`), authenticating with whatever the
/// CLI itself is logged into rather than an API key.
/// See https://code.claude.com/docs/en/headless.
///
/// The CLI takes a text prompt, so attachments are written to a temporary
/// folder that is the only place Claude may read from (its `Read` tool is
/// the only one enabled), and deleted afterwards.
class ClaudeCodeProvider implements AiChatProvider {
  ClaudeCodeProvider({this.model, this.executable = 'claude'});

  /// A model alias (`sonnet`, `opus`, ...) or full model name. Omit to use
  /// the CLI's own default.
  final String? model;

  /// The `claude` binary to invoke; overridable for tests.
  final String executable;

  @override
  String get id => 'claude-code';

  @override
  Future<String> sendMessage(
    List<AiMessage> messages, {
    String? systemPrompt,
    bool jsonOutput = false,
    AiCancellation? cancellation,
  }) async {
    if (kIsWeb) {
      throw AiProviderException(
        id,
        'Claude Code runs as a local CLI and is not available in the web app.',
      );
    }
    cancellation?.throwIfCancelled();

    final attachments = [for (final m in messages) ...m.attachments];
    final attachmentDir = attachments.isEmpty
        ? null
        : await Directory.systemTemp.createTemp('slide_book_ai_');
    try {
      final attachmentPaths = <String>[];
      for (final (i, a) in attachments.indexed) {
        final path = p.join(attachmentDir!.path, '${i + 1}_${p.basename(a.name)}');
        await File(path).writeAsBytes(a.bytes);
        attachmentPaths.add(path);
      }

      final system = [
        ?systemPrompt,
        ...messages.where((m) => m.role == AiRole.system).map((m) => m.content),
      ].join('\n\n');
      final prompt = [
        if (attachmentPaths.isNotEmpty)
          'Attached files (read them with the Read tool before answering):\n'
              '${attachmentPaths.map((path) => '- $path').join('\n')}',
        ...messages
            .where((m) => m.role != AiRole.system)
            .map((m) => '${m.role == AiRole.user ? 'User' : 'Assistant'}: ${m.content}'),
      ].join('\n\n');

      final result = await _run([
        '--bare',
        '--tools', attachmentDir == null ? '' : 'Read',
        if (attachmentDir != null) ...[
          '--allowedTools', 'Read',
          '--add-dir', attachmentDir.path,
        ],
        '--permission-prompts', 'none',
        '--output-format', 'json',
        if (model != null) ...['--model', model!],
        if (system.isNotEmpty) ...['--append-system-prompt', system],
        '-p', prompt,
      ], cancellation);

      if (result.exitCode != 0) {
        final message = result.stderr.isNotEmpty ? result.stderr : result.stdout;
        throw AiProviderException(id, message, statusCode: result.exitCode);
      }

      final json = jsonDecode(result.stdout) as Map<String, dynamic>;
      if (json['is_error'] == true) {
        throw AiProviderException(
          id,
          json['result'] as String? ?? 'Claude Code returned an error',
        );
      }
      return json['result'] as String;
    } finally {
      await attachmentDir?.delete(recursive: true);
    }
  }

  /// Runs the CLI, killing it if [cancellation] is cancelled meanwhile.
  Future<({int exitCode, String stdout, String stderr})> _run(
    List<String> arguments,
    AiCancellation? cancellation,
  ) async {
    final Process process;
    try {
      process = await Process.start(executable, arguments);
    } on ProcessException catch (e) {
      throw AiProviderException(
        id,
        'Claude Code CLI not found on PATH. Install it from '
        'https://code.claude.com/docs/en/headless. (${e.message})',
      );
    }
    unawaited(process.stdin.close());

    final watcher = cancellation == null
        ? null
        : Timer.periodic(const Duration(milliseconds: 200), (_) {
            if (cancellation.isCancelled) process.kill();
          });
    try {
      final stdout = process.stdout.transform(utf8.decoder).join();
      final stderr = process.stderr.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;
      cancellation?.throwIfCancelled();
      return (exitCode: exitCode, stdout: await stdout, stderr: await stderr);
    } finally {
      watcher?.cancel();
    }
  }

  /// Whether the `claude` CLI is installed and runnable, checked with
  /// `claude --version`. Always false on web, which can't run a local CLI.
  static Future<bool> isInstalled({String executable = 'claude'}) async {
    if (kIsWeb) return false;
    try {
      final result = await Process.run(executable, ['--version']);
      return result.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }
}
