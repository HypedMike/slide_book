import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/local_storage.dart';
import '../models/app_settings.dart';

/// Persists [AppSettings] to [LocalStorage]. The API key is stored in plain
/// text, like the rest of local storage.
class SettingsRepository {
  SettingsRepository(this._storage);

  static const _settingsKey = 'settings';

  final LocalStorage _storage;

  AppSettings getSettings() {
    final json = _storage.getJson(_settingsKey);
    if (json == null) return const AppSettings();
    return AppSettings.fromJson(json);
  }

  Future<void> saveSettings(AppSettings settings) =>
      _storage.setJson(_settingsKey, settings.toJson());
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(localStorageProvider)),
);
