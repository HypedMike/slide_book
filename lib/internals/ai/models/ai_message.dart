import 'ai_attachment.dart';

enum AiRole { system, user, assistant }

class AiMessage {
  const AiMessage({
    required this.role,
    required this.content,
    this.attachments = const [],
  });

  final AiRole role;
  final String content;

  /// Files sent before [content]. Only supported on [AiRole.user] messages.
  final List<AiAttachment> attachments;

  const AiMessage.system(this.content)
    : role = AiRole.system,
      attachments = const [];
  const AiMessage.user(this.content, {this.attachments = const []})
    : role = AiRole.user;
  const AiMessage.assistant(this.content)
    : role = AiRole.assistant,
      attachments = const [];
}
