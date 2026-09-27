import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/local_storage.dart';
import '../storage/resource_file_storage.dart';

/// The folder chosen by the user where resource files are saved.
/// State is `null` until the user picks one.
class ResourcesDirectoryStore extends Notifier<String?> {
  static const _key = 'resourcesDirectory';

  LocalStorage get _storage => ref.read(localStorageProvider);

  @override
  String? build() => ref.watch(localStorageProvider).getString(_key);

  Future<void> setDirectory(String path) async {
    await _storage.setString(_key, path);
    state = path;
  }

  /// Opens the system folder picker. Returns the chosen path, or `null` if
  /// the user cancelled.
  Future<String?> pickDirectory() async {
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Choose where to save resources',
      initialDirectory: state,
    );
    if (path != null) await setDirectory(path);
    return path;
  }
}

final resourcesDirectoryStoreProvider =
    NotifierProvider<ResourcesDirectoryStore, String?>(
      ResourcesDirectoryStore.new,
    );

/// `null` until a resources folder has been chosen.
final resourceFileStorageProvider = Provider<ResourceFileStorage?>((ref) {
  final directory = ref.watch(resourcesDirectoryStoreProvider);
  return directory == null ? null : ResourceFileStorage(directory);
});
