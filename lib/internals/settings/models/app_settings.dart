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
    this.models = const {},
  });

  final AiProviderKind provider;

  /// API key for [provider]. Empty when not set.
  final String apiKey;

  /// Language lessons are written in, one of [outputLanguages].
  final String outputLanguage;

  /// Model name chosen for each provider. Providers without an entry (or
  /// with a blank one) use their default model.
  final Map<AiProviderKind, String> models;

  /// The model to use for [kind], or `null` for the provider's default.
  String? modelFor(AiProviderKind kind) {
    final model = models[kind]?.trim() ?? '';
    return model.isEmpty ? null : model;
  }

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  /// Whether [provider] can be used: it has an API key, or it is Claude
  /// Code, which authenticates through its own CLI login instead.
  bool get isAiConfigured =>
      provider == AiProviderKind.claudeCode || hasApiKey;

  AppSettings copyWith({
    AiProviderKind? provider,
    String? apiKey,
    String? outputLanguage,
    Map<AiProviderKind, String>? models,
  }) {
    return AppSettings(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      outputLanguage: outputLanguage ?? this.outputLanguage,
      models: models ?? this.models,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const defaults = AppSettings();
    final provider = AiProviderKind.values.asNameMap()[json['provider']];
    final language = json['outputLanguage'] as String?;
    final rawModels = json['models'];
    final models = <AiProviderKind, String>{};
    if (rawModels is Map) {
      for (final kind in AiProviderKind.values) {
        final value = rawModels[kind.name];
        if (value is String) models[kind] = value;
      }
    }
    return AppSettings(
      provider: provider ?? defaults.provider,
      apiKey: json['apiKey'] as String? ?? defaults.apiKey,
      outputLanguage: outputLanguages.contains(language)
          ? language!
          : defaults.outputLanguage,
      models: models,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provider': provider.name,
      'apiKey': apiKey,
      'outputLanguage': outputLanguage,
      'models': {for (final e in models.entries) e.key.name: e.value},
    };
  }
}
