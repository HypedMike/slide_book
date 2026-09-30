import 'dart:typed_data';

import 'package:idb_shim/idb_browser.dart';
import 'package:path/path.dart' as p;

import '../models/resource.dart';
import 'resource_file_storage.dart';

/// [ResourceFileStorage] backed by IndexedDB (via `idb_shim`) — used on web,
/// where there is no filesystem to write files to.
///
/// Bytes are stored keyed by resource id in a single object store, alongside
/// the owning `lessonId` so [deleteLessonFiles] can find them again;
/// [Resource.source] holds the resource id itself rather than a path.
class IndexedDbResourceFileStorage implements ResourceFileStorage {
  IndexedDbResourceFileStorage._(this._db);

  static const storeName = 'resource_files';

  final Database _db;

  /// Opens (creating if needed) the IndexedDB database that holds resource
  /// bytes. Pass [factory] to use a different [IdbFactory] — e.g.
  /// `idbFactoryMemory` in tests, where no real browser IndexedDB exists.
  /// Defaults to the real browser one.
  static Future<IndexedDbResourceFileStorage> open({
    String name = 'slide_book_files',
    int version = 1,
    IdbFactory? factory,
  }) async {
    final idbFactory = factory ?? idbFactoryBrowser;
    final db = await idbFactory.open(
      name,
      version: version,
      onUpgradeNeeded: (VersionChangeEvent event) {
        final db = event.database;
        if (!db.objectStoreNames.contains(storeName)) {
          db.createObjectStore(storeName, keyPath: 'id');
        }
      },
    );
    return IndexedDbResourceFileStorage._(db);
  }

  @override
  Future<Resource> saveFile(
    String lessonId,
    String fileName,
    Uint8List bytes,
  ) async {
    final type = ResourceFileStorage.typeForFile(fileName);
    if (type == null) {
      throw ArgumentError.value(
        fileName,
        'fileName',
        'Only PDFs and images are supported',
      );
    }

    final resource = Resource.createFile(
      p.basenameWithoutExtension(fileName),
      type,
      '',
    );
    final txn = _db.transaction(storeName, idbModeReadWrite);
    await txn.objectStore(storeName).put({
      'id': resource.id,
      'lessonId': lessonId,
      'bytes': bytes,
    });
    await txn.completed;

    resource.source = resource.id;
    return resource;
  }

  @override
  Future<Uint8List?> readFile(Resource resource) async {
    if (!resource.isFile) return null;
    final txn = _db.transaction(storeName, idbModeReadOnly);
    final row = await txn.objectStore(storeName).getObject(resource.source);
    await txn.completed;
    if (row == null) return null;

    final bytes = (row as Map)['bytes'];
    if (bytes is Uint8List) return bytes;
    return Uint8List.fromList(List<int>.from(bytes as List));
  }

  @override
  Future<void> deleteFile(Resource resource) async {
    if (!resource.isFile) return;
    final txn = _db.transaction(storeName, idbModeReadWrite);
    await txn.objectStore(storeName).delete(resource.source);
    await txn.completed;
  }

  @override
  Future<void> deleteLessonFiles(String lessonId) async {
    final ids = await _idsForLesson(lessonId);
    final txn = _db.transaction(storeName, idbModeReadWrite);
    final store = txn.objectStore(storeName);
    for (final id in ids) {
      await store.delete(id);
    }
    await txn.completed;
  }

  Future<List<Object>> _idsForLesson(String lessonId) async {
    final txn = _db.transaction(storeName, idbModeReadOnly);
    final ids = await txn
        .objectStore(storeName)
        .openCursor(autoAdvance: true)
        .where((cursor) => (cursor.value as Map)['lessonId'] == lessonId)
        .map((cursor) => cursor.key as Object)
        .toList();
    await txn.completed;
    return ids;
  }
}
