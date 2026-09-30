import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../models/resource.dart';

/// Where file resources (PDFs, images) are persisted.
///
/// Two implementations exist: [DiskResourceFileStorage] writes to a real
/// folder on disk (desktop/mobile), and [IndexedDbResourceFileStorage]
/// stores bytes in the browser's IndexedDB (web, where there is no
/// filesystem to write to). Callers depend only on this interface so the
/// backend can be swapped per platform — see `resourceFileStorageProvider`.
abstract class ResourceFileStorage {
  static const _pdfExtensions = {'.pdf'};
  static const _imageExtensions = {
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
  };

  /// Returns the resource type for [fileName], or `null` if it is not a
  /// supported PDF or image.
  static ResourceType? typeForFile(String fileName) {
    final extension = p.extension(fileName).toLowerCase();
    if (_pdfExtensions.contains(extension)) return ResourceType.pdf;
    if (_imageExtensions.contains(extension)) return ResourceType.image;
    return null;
  }

  /// Stores [bytes] for a lesson and returns a [Resource] pointing to them.
  Future<Resource> saveFile(String lessonId, String fileName, Uint8List bytes);

  /// Reads back the bytes stored for [resource], or `null` if there are none.
  Future<Uint8List?> readFile(Resource resource);

  /// Deletes the stored bytes of [resource]. Links are ignored.
  Future<void> deleteFile(Resource resource);

  /// Deletes every stored file of a lesson.
  Future<void> deleteLessonFiles(String lessonId);
}
