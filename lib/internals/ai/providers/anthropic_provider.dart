import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_message.dart';
import 'ai_provider.dart';

/// Talks to Anthropic's Messages API (Claude).
class AnthropicProvider implements AiChatProvider {
  AnthropicProvider({
    required this.apiKey,
    this.model = defaultModel,
    this.maxTokens = 16000,
    http.Client? client,
  }) : _client = client ?? http.Client();

  static const defaultModel = 'claude-opus-5';
  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _apiVersion = '2023-06-01';

  final String apiKey;
  final String model;
  final int maxTokens;
  final http.Client _client;

  @override
  String get id => 'anthropic';

  @override
  Future<String> sendMessage(
    List<AiMessage> messages, {
    String? systemPrompt,
  }) async {
    final system = [
      ?systemPrompt,
      ...messages.where((m) => m.role == AiRole.system).map((m) => m.content),
    ].join('\n\n');
    final turns = messages.where((m) => m.role != AiRole.system);

    final response = await _client.post(
      Uri.parse(_endpoint),
      headers: {
        'x-api-key': apiKey,
        'anthropic-version': _apiVersion,
        'content-type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': maxTokens,
        if (system.isNotEmpty) 'system': system,
        'messages': turns
            .map((m) => {'role': m.role.name, 'content': m.content})
            .toList(),
      }),
    );

    if (response.statusCode != 200) {
      throw AiProviderException(
        id,
        response.body,
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json['stop_reason'] == 'refusal') {
      final category = (json['stop_details'] as Map<String, dynamic>?)?['category'];
      throw AiProviderException(
        id,
        'Request refused${category != null ? ' ($category)' : ''}',
      );
    }

    final content = json['content'] as List<dynamic>;
    return content
        .whereType<Map<String, dynamic>>()
        .where((block) => block['type'] == 'text')
        .map((block) => block['text'] as String)
        .join();
  }
}
