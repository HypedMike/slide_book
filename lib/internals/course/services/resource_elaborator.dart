import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../ai/models/ai_attachment.dart';
import '../../ai/models/ai_cancellation.dart';
import '../../ai/models/ai_message.dart';
import '../../ai/models/prompt_kind.dart';
import '../../ai/providers/ai_provider.dart';
import '../models/elaboration_block.dart';
import '../models/resource.dart';
import '../models/resource_elaboration.dart';
import 'elaboration_prompts.dart';

/// Thrown when the model's reply can't be parsed into the expected shape,
/// even after asking it once to fix it.
class ElaborationFormatException implements Exception {
  ElaborationFormatException(this.message);
  final String message;

  @override
  String toString() => 'ElaborationFormatException: $message';
}

/// Runs the two AI steps that turn a resource into a lesson: [outline] and
/// then [section] for every planned section. Stateless; persistence and
/// progress are handled by `ElaborationStore`.
class ResourceElaborator {
  ResourceElaborator(this._provider, {this.prompts = const {}});

  final AiChatProvider _provider;

  /// Custom prompt templates; kinds without an entry use the defaults.
  final Map<PromptKind, String> prompts;

  static const _mimeTypes = {
    '.pdf': 'application/pdf',
    '.png': 'image/png',
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.gif': 'image/gif',
    '.webp': 'image/webp',
    '.bmp': 'image/bmp',
  };

  /// Wraps a file resource's [bytes] for sending to the model.
  static AiAttachment attachmentFor(Resource resource, Uint8List bytes) {
    final extension = p.extension(resource.source).toLowerCase();
    final mimeType = resource.type == ResourceType.pdf
        ? 'application/pdf'
        : _mimeTypes[extension] ?? 'image/png';
    return AiAttachment(name: resource.name, mimeType: mimeType, bytes: bytes);
  }

  /// Plans the lesson: returns its sections, each with only a brief.
  Future<List<ElaborationSection>> outline({
    required AiAttachment source,
    required String language,
    AiCancellation? cancellation,
  }) async {
    final json = await _requestJson(
      systemPrompt: ElaborationPrompts.outlineSystemPrompt(
        language,
        template: prompts[PromptKind.outlineSystem],
      ),
      message: AiMessage.user(
        ElaborationPrompts.outlineUserPrompt(
          source.name,
          template: prompts[PromptKind.outlineUser],
        ),
        attachments: [source],
      ),
      cancellation: cancellation,
    );
    return parseOutline(json);
  }

  /// Writes the content of `elaboration.sections[index]`.
  Future<List<ElaborationBlock>> section({
    required AiAttachment source,
    required ResourceElaboration elaboration,
    required int index,
    AiCancellation? cancellation,
  }) async {
    final json = await _requestJson(
      systemPrompt: ElaborationPrompts.sectionSystemPrompt(
        elaboration.language,
        template: prompts[PromptKind.sectionSystem],
      ),
      message: AiMessage.user(
        ElaborationPrompts.sectionUserPrompt(
          source.name,
          elaboration,
          index,
          template: prompts[PromptKind.sectionUser],
        ),
        attachments: [source],
      ),
      cancellation: cancellation,
    );
    return parseSection(json);
  }

  /// Sends [message] and decodes the reply as a JSON object. If it isn't
  /// one, asks the model once to reply again with valid JSON.
  Future<Map<String, dynamic>> _requestJson({
    required String systemPrompt,
    required AiMessage message,
    AiCancellation? cancellation,
  }) async {
    final reply = await _provider.sendMessage(
      [message],
      systemPrompt: systemPrompt,
      jsonOutput: true,
      cancellation: cancellation,
    );
    final json = decodeJsonObject(reply);
    if (json != null) return json;

    final retry = await _provider.sendMessage(
      [
        message,
        AiMessage.assistant(reply),
        const AiMessage.user(ElaborationPrompts.invalidJsonRetry),
      ],
      systemPrompt: systemPrompt,
      jsonOutput: true,
      cancellation: cancellation,
    );
    final retried = decodeJsonObject(retry);
    if (retried != null) return retried;
    throw ElaborationFormatException('The AI did not reply with valid JSON');
  }

  /// Decodes the first JSON object in [reply], tolerating code fences or
  /// prose around it. Returns `null` if there is none.
  static Map<String, dynamic>? decodeJsonObject(String reply) {
    final start = reply.indexOf('{');
    final end = reply.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    try {
      final decoded = jsonDecode(reply.substring(start, end + 1));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static List<ElaborationSection> parseOutline(Map<String, dynamic> json) {
    final sections = json['sections'];
    if (sections is! List) {
      throw ElaborationFormatException('The lesson plan has no sections');
    }
    final parsed = [
      for (final s in sections.whereType<Map<String, dynamic>>())
        if (s['title'] is String && (s['title'] as String).trim().isNotEmpty)
          ElaborationSection(
            title: (s['title'] as String).trim(),
            brief: s['brief'] is String ? s['brief'] as String : '',
          ),
    ];
    if (parsed.isEmpty) {
      throw ElaborationFormatException('The lesson plan has no sections');
    }
    return parsed;
  }

  /// Parses a section reply, skipping malformed or unknown blocks rather
  /// than failing the whole section over one of them.
  static List<ElaborationBlock> parseSection(Map<String, dynamic> json) {
    final blocks = json['blocks'];
    if (blocks is! List) {
      throw ElaborationFormatException('The section has no content');
    }
    final parsed = <ElaborationBlock>[];
    for (final b in blocks.whereType<Map<String, dynamic>>()) {
      final title = b['title'] is String ? b['title'] as String : '';
      final block = switch ((b['type'], b['markdown'], b['html'])) {
        ('markdown', final String markdown, _) when markdown.trim().isNotEmpty =>
          MarkdownBlock(markdown),
        ('visualization', _, final String html) when html.trim().isNotEmpty =>
          VisualizationBlock(title: title, html: html),
        ('exercise', _, final String html) when html.trim().isNotEmpty =>
          ExerciseBlock(title: title, html: html),
        _ => null,
      };
      if (block != null) parsed.add(block);
    }
    if (parsed.isEmpty) {
      throw ElaborationFormatException('The section has no content');
    }
    return parsed;
  }
}
