import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/local_storage.dart';
import '../storage/disk_resource_file_storage.dart';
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

/// Backend for storing resource files. On desktop/mobile this is `null`
/// until the user picks a folder; on web it must be overridden in `main()`
/// with an [IndexedDbResourceFileStorage], since there is no folder to pick.
final resourceFileStorageProvider = Provider<ResourceFileStorage?>((ref) {
  if (kIsWeb) {
    throw UnimplementedError('resourceFileStorageProvider not overridden');
  }
  final directory = ref.watch(resourcesDirectoryStoreProvider);
  return directory == null ? null : DiskResourceFileStorage(directory);
});
