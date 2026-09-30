import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_attachment.dart';
import '../models/ai_cancellation.dart';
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
    bool jsonOutput = false,
    AiCancellation? cancellation,
  }) async {
    final response = await postCancellable(
      _client,
      Uri.parse(_endpoint),
      cancellation: cancellation,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': maxTokens,
        if (jsonOutput) 'response_format': {'type': 'json_object'},
        'messages': [
          if (systemPrompt != null) {'role': 'system', 'content': systemPrompt},
          ...messages.map((m) => {'role': m.role.name, 'content': _content(m)}),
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

    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>;
    final choice = choices.first as Map<String, dynamic>;
    if (choice['finish_reason'] == 'length') {
      throw AiProviderException(id, 'The reply was cut off at $maxTokens tokens');
    }
    final message = choice['message'] as Map<String, dynamic>;
    return message['content'] as String;
  }

  Object _content(AiMessage message) {
    if (message.attachments.isEmpty) return message.content;
    return [
      for (final a in message.attachments) _attachmentPart(a),
      {'type': 'text', 'text': message.content},
    ];
  }

  Map<String, dynamic> _attachmentPart(AiAttachment attachment) {
    final dataUrl = 'data:${attachment.mimeType};base64,${base64Encode(attachment.bytes)}';
    if (attachment.isPdf) {
      return {
        'type': 'file',
        'file': {'filename': attachment.name, 'file_data': dataUrl},
      };
    }
    if (attachment.isImage) {
      return {
        'type': 'image_url',
        'image_url': {'url': dataUrl},
      };
    }
    throw AiProviderException(id, 'Unsupported attachment type ${attachment.mimeType}');
  }
}
