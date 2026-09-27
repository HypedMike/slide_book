import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_message.dart';
import 'ai_provider.dart';

/// Talks to OpenAI's Chat Completions API.
class OpenAiProvider implements AiChatProvider {
  OpenAiProvider({
    required this.apiKey,
    this.model = defaultModel,
    this.maxTokens = 16000,
    http.Client? client,
  }) : _client = client ?? http.Client();

  static const defaultModel = 'gpt-4o';
  static const _endpoint = 'https://api.openai.com/v1/chat/completions';

  final String apiKey;
  final String model;
  final int maxTokens;
  final http.Client _client;

  @override
  String get id => 'openai';

  @override
  Future<String> sendMessage(
    List<AiMessage> messages, {
    String? systemPrompt,
  }) async {
    final response = await _client.post(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': maxTokens,
        'messages': [
          if (systemPrompt != null) {'role': 'system', 'content': systemPrompt},
          ...messages.map((m) => {'role': m.role.name, 'content': m.content}),
        ],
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
    final choices = json['choices'] as List<dynamic>;
    final message = (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>;
    return message['content'] as String;
  }
}
