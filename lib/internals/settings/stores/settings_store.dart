import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Holds the user's settings in memory and keeps them in sync with local
/// storage.
class SettingsStore extends Notifier<AppSettings> {
  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).getSettings();

  Future<void> save(AppSettings settings) async {
    await _repository.saveSettings(settings);
    state = settings;
  }
}

final settingsStoreProvider = NotifierProvider<SettingsStore, AppSettings>(
  SettingsStore.new,
);
