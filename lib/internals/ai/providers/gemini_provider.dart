import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_cancellation.dart';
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
    bool jsonOutput = false,
    AiCancellation? cancellation,
  }) async {
    final system = [
      ?systemPrompt,
      ...messages.where((m) => m.role == AiRole.system).map((m) => m.content),
    ].join('\n\n');
    final turns = messages.where((m) => m.role != AiRole.system);

    final response = await postCancellable(
      _client,
      Uri.parse('$_baseUrl/$model:generateContent?key=$apiKey'),
      cancellation: cancellation,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        if (system.isNotEmpty)
          'system_instruction': {
            'parts': [
              {'text': system},
            ],
          },
        if (jsonOutput)
          'generationConfig': {'responseMimeType': 'application/json'},
        'contents': turns
            .map(
              (m) => {
                'role': m.role == AiRole.assistant ? 'model' : 'user',
                'parts': [
                  for (final a in m.attachments)
                    {
                      'inline_data': {
                        'mime_type': a.mimeType,
                        'data': base64Encode(a.bytes),
                      },
                    },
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

    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw AiProviderException(id, 'No candidates returned: ${response.body}');
    }

    final candidate = candidates.first as Map<String, dynamic>;
    if (candidate['finishReason'] == 'MAX_TOKENS') {
      throw AiProviderException(id, 'The reply was cut off by the token limit');
    }
    final content = candidate['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    return parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'] as String? ?? '')
        .join();
  }
}
