import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/ai_attachment.dart';
import '../models/ai_cancellation.dart';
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
      Uri.parse(_endpoint),
      cancellation: cancellation,
      headers: {
        'x-api-key': apiKey,
        'anthropic-version': _apiVersion,
        'content-type': 'application/json',
        // Required by the API for requests made from a browser (CORS).
        if (kIsWeb) 'anthropic-dangerous-direct-browser-access': 'true',
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': maxTokens,
        if (system.isNotEmpty) 'system': system,
        'messages': turns
            .map((m) => {'role': m.role.name, 'content': _content(m)})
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

    if (json['stop_reason'] == 'refusal') {
      final category = (json['stop_details'] as Map<String, dynamic>?)?['category'];
      throw AiProviderException(
        id,
        'Request refused${category != null ? ' ($category)' : ''}',
      );
    }
    if (json['stop_reason'] == 'max_tokens') {
      throw AiProviderException(id, 'The reply was cut off at $maxTokens tokens');
    }

    final content = json['content'] as List<dynamic>;
    return content
        .whereType<Map<String, dynamic>>()
        .where((block) => block['type'] == 'text')
        .map((block) => block['text'] as String)
        .join();
  }

  Object _content(AiMessage message) {
    if (message.attachments.isEmpty) return message.content;
    return [
      for (final a in message.attachments) _attachmentBlock(a),
      {'type': 'text', 'text': message.content},
    ];
  }

  Map<String, dynamic> _attachmentBlock(AiAttachment attachment) {
    final source = {
      'type': 'base64',
      'media_type': attachment.mimeType,
      'data': base64Encode(attachment.bytes),
    };
    if (attachment.isPdf) return {'type': 'document', 'source': source};
    if (attachment.isImage) return {'type': 'image', 'source': source};
    throw AiProviderException(id, 'Unsupported attachment type ${attachment.mimeType}');
  }
}
