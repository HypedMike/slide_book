import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/stores/settings_store.dart';
import '../providers/ai_provider.dart';

/// The [AiChatProvider] configured in Settings, or `null` when it needs an
/// API key and none has been saved yet.
final aiChatProviderProvider = Provider<AiChatProvider?>((ref) {
  final settings = ref.watch(settingsStoreProvider);
  if (!settings.isAiConfigured) return null;
  return createAiProvider(
    settings.provider,
    apiKey: settings.apiKey.trim(),
    model: settings.modelFor(settings.provider),
  );
});
