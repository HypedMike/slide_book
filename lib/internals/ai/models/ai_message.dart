enum AiRole { system, user, assistant }

class AiMessage {
  const AiMessage({required this.role, required this.content});

  final AiRole role;
  final String content;

  const AiMessage.system(this.content) : role = AiRole.system;
  const AiMessage.user(this.content) : role = AiRole.user;
  const AiMessage.assistant(this.content) : role = AiRole.assistant;
}
