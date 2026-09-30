import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../models/resource.dart';
import 'resource_file_storage.dart';

/// [ResourceFileStorage] that writes files into a folder on the user's
/// computer — used on desktop and mobile, where a real filesystem exists.
///
/// Files are laid out as `<rootPath>/<lessonId>/<resourceId>.<ext>` so that
/// two resources with the same original file name never overwrite each other.
class DiskResourceFileStorage implements ResourceFileStorage {
  DiskResourceFileStorage(this.rootPath);

  final String rootPath;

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
    final lessonDir = await Directory(
      p.join(rootPath, lessonId),
    ).create(recursive: true);
    final destination = p.join(
      lessonDir.path,
      '${resource.id}${p.extension(fileName).toLowerCase()}',
    );

    await File(destination).writeAsBytes(bytes);
    resource.source = destination;
    return resource;
  }

  @override
  Future<Uint8List?> readFile(Resource resource) async {
    if (!resource.isFile) return null;
    final file = File(resource.source);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> deleteFile(Resource resource) async {
    if (!resource.isFile) return;
    final file = File(resource.source);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteLessonFiles(String lessonId) async {
    final lessonDir = Directory(p.join(rootPath, lessonId));
    if (await lessonDir.exists()) await lessonDir.delete(recursive: true);
  }
}
