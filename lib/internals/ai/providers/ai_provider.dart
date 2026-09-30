import 'package:http/http.dart' as http;

import '../models/ai_cancellation.dart';
import '../models/ai_message.dart';
import 'anthropic_provider.dart';
import 'claude_code_provider.dart';
import 'gemini_provider.dart';
import 'openai_provider.dart';

/// Common interface implemented by every AI backend the app can talk to.
abstract class AiChatProvider {
  /// Stable identifier for the provider, e.g. `'openai'` or `'anthropic'`.
  String get id;

  /// Sends [messages] to the model and returns the assistant's reply text.
  ///
  /// [systemPrompt], when given, is used as the model's system/instructions
  /// message regardless of how the underlying API expects it to be passed.
  ///
  /// [jsonOutput] asks the API for a JSON object reply where it supports
  /// that natively; the prompt must still ask for JSON, since not every
  /// provider enforces it.
  ///
  /// Throws [AiCancelledException] if [cancellation] is cancelled before
  /// the reply arrives.
  Future<String> sendMessage(
    List<AiMessage> messages, {
    String? systemPrompt,
    bool jsonOutput = false,
    AiCancellation? cancellation,
  });
}

/// POSTs [body] through [cancellation]'s client when given (so cancelling
/// aborts it), [fallback] otherwise, translating a cancelled request into
/// [AiCancelledException].
Future<http.Response> postCancellable(
  http.Client fallback,
  Uri url, {
  required Map<String, String> headers,
  required String body,
  AiCancellation? cancellation,
}) async {
  cancellation?.throwIfCancelled();
  final client = cancellation?.client ?? fallback;
  try {
    final response = await client.post(url, headers: headers, body: body);
    cancellation?.throwIfCancelled();
    return response;
  } on http.ClientException {
    cancellation?.throwIfCancelled();
    rethrow;
  }
}

/// Thrown when a provider's HTTP request fails or the model declines to
/// answer.
class AiProviderException implements Exception {
  AiProviderException(this.providerId, this.message, {this.statusCode});

  final String providerId;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AiProviderException($providerId, $statusCode): $message';
}

enum AiProviderKind { openAi, anthropic, gemini, claudeCode }

/// Builds the [AiChatProvider] for [kind], using [model] if given or each
/// provider's default model otherwise.
///
/// [apiKey] is required for every kind except [AiProviderKind.claudeCode],
/// which authenticates through the locally installed `claude` CLI instead.
AiChatProvider createAiProvider(
  AiProviderKind kind, {
  String? apiKey,
  String? model,
}) {
  if (kind != AiProviderKind.claudeCode && (apiKey == null || apiKey.isEmpty)) {
    throw ArgumentError.value(apiKey, 'apiKey', 'required for $kind');
  }
  return switch (kind) {
    AiProviderKind.openAi => OpenAiProvider(apiKey: apiKey!, model: model ?? OpenAiProvider.defaultModel),
    AiProviderKind.anthropic => AnthropicProvider(apiKey: apiKey!, model: model ?? AnthropicProvider.defaultModel),
    AiProviderKind.gemini => GeminiProvider(apiKey: apiKey!, model: model ?? GeminiProvider.defaultModel),
    AiProviderKind.claudeCode => ClaudeCodeProvider(model: model),
  };
}
