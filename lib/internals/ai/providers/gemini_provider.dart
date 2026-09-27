import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_message.dart';
import 'ai_provider.dart';

/// Talks to Google's Gemini API (`generateContent`).
class GeminiProvider implements AiChatProvider {
  GeminiProvider({
    required this.apiKey,
    this.model = defaultModel,
    http.Client? client,
  }) : _client = client ?? http.Client();

  static const defaultModel = 'gemini-2.5-flash';
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  final String apiKey;
  final String model;
  final http.Client _client;

  @override
  String get id => 'gemini';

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
      Uri.parse('$_baseUrl/$model:generateContent?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        if (system.isNotEmpty)
          'system_instruction': {
            'parts': [
              {'text': system},
            ],
          },
        'contents': turns
            .map(
              (m) => {
                'role': m.role == AiRole.assistant ? 'model' : 'user',
                'parts': [
                  {'text': m.content},
                ],
              },
            )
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
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw AiProviderException(id, 'No candidates returned: ${response.body}');
    }

    final content = (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    return parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'] as String? ?? '')
        .join();
  }
}
