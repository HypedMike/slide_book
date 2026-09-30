import '../../ai/providers/ai_provider.dart';

/// Languages the AI can be asked to write lessons in.
const outputLanguages = [
  'English',
  'Italian',
  'Spanish',
  'French',
  'German',
  'Portuguese',
  'Korean',
  'Japanese',
  'Chinese',
];

/// The user's AI and generation preferences.
class AppSettings {
  const AppSettings({
    this.provider = AiProviderKind.anthropic,
    this.apiKey = '',
    this.outputLanguage = 'English',
  });

  final AiProviderKind provider;

  /// API key for [provider]. Empty when not set.
  final String apiKey;

  /// Language lessons are written in, one of [outputLanguages].
  final String outputLanguage;

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  /// Whether [provider] can be used: it has an API key, or it is Claude
  /// Code, which authenticates through its own CLI login instead.
  bool get isAiConfigured =>
      provider == AiProviderKind.claudeCode || hasApiKey;

  AppSettings copyWith({
    AiProviderKind? provider,
    String? apiKey,
    String? outputLanguage,
  }) {
    return AppSettings(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      outputLanguage: outputLanguage ?? this.outputLanguage,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const defaults = AppSettings();
    final provider = AiProviderKind.values.asNameMap()[json['provider']];
    final language = json['outputLanguage'] as String?;
    return AppSettings(
      provider: provider ?? defaults.provider,
      apiKey: json['apiKey'] as String? ?? defaults.apiKey,
      outputLanguage: outputLanguages.contains(language)
          ? language!
          : defaults.outputLanguage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provider': provider.name,
      'apiKey': apiKey,
      'outputLanguage': outputLanguage,
    };
  }
}
