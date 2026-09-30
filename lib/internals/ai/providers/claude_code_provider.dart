import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../models/ai_message.dart';
import 'ai_provider.dart';

/// Talks to a locally installed Claude Code CLI in headless mode
/// (`claude -p --output-format json`), authenticating with whatever the
/// CLI itself is logged into rather than an API key.
/// See https://code.claude.com/docs/en/headless.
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
  }) async {
    if (kIsWeb) {
      throw AiProviderException(
        id,
        'Claude Code runs as a local CLI and is not available in the web app.',
      );
    }

    final system = [
      ?systemPrompt,
      ...messages.where((m) => m.role == AiRole.system).map((m) => m.content),
    ].join('\n\n');
    final prompt = messages
        .where((m) => m.role != AiRole.system)
        .map((m) => '${m.role == AiRole.user ? 'User' : 'Assistant'}: ${m.content}')
        .join('\n\n');

    final ProcessResult result;
    try {
      result = await Process.run(executable, [
        '--bare',
        '--tools', '',
        '--permission-prompts', 'none',
        '--output-format', 'json',
        if (model != null) ...['--model', model!],
        if (system.isNotEmpty) ...['--append-system-prompt', system],
        '-p', prompt,
      ]);
    } on ProcessException catch (e) {
      throw AiProviderException(
        id,
        'Claude Code CLI not found on PATH. Install it from '
        'https://code.claude.com/docs/en/headless. (${e.message})',
      );
    }

    if (result.exitCode != 0) {
      final message = (result.stderr as String).isNotEmpty
          ? result.stderr as String
          : result.stdout as String;
      throw AiProviderException(id, message, statusCode: result.exitCode);
    }

    final json = jsonDecode(result.stdout as String) as Map<String, dynamic>;
    if (json['is_error'] == true) {
      throw AiProviderException(
        id,
        json['result'] as String? ?? 'Claude Code returned an error',
      );
    }
    return json['result'] as String;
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
