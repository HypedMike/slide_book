import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/resource.dart';

/// Copies PDF and image resources into a folder on the user's computer.
///
/// Files are laid out as `<rootPath>/<lessonId>/<resourceId>.<ext>` so that
/// two resources with the same original file name never overwrite each other.
class ResourceFileStorage {
  ResourceFileStorage(this.rootPath);

  final String rootPath;

  static const _pdfExtensions = {'.pdf'};
  static const _imageExtensions = {
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
  };

  /// Returns the resource type for [filePath], or `null` if it is not a
  /// supported PDF or image.
  static ResourceType? typeForFile(String filePath) {
    final extension = p.extension(filePath).toLowerCase();
    if (_pdfExtensions.contains(extension)) return ResourceType.pdf;
    if (_imageExtensions.contains(extension)) return ResourceType.image;
    return null;
  }

  /// Copies [sourcePath] into the lesson folder and returns a [Resource]
  /// pointing to the copy.
  Future<Resource> saveFile(String lessonId, String sourcePath) async {
    final type = typeForFile(sourcePath);
    if (type == null) {
      throw ArgumentError.value(
        sourcePath,
        'sourcePath',
        'Only PDFs and images are supported',
      );
    }

    final resource = Resource.createFile(
      p.basenameWithoutExtension(sourcePath),
      type,
      '',
    );
    final lessonDir = await Directory(
      p.join(rootPath, lessonId),
    ).create(recursive: true);
    final destination = p.join(
      lessonDir.path,
      '${resource.id}${p.extension(sourcePath).toLowerCase()}',
    );

    await File(sourcePath).copy(destination);
    resource.source = destination;
    return resource;
  }

  /// Deletes the stored file of [resource]. Links are ignored.
  Future<void> deleteFile(Resource resource) async {
    if (!resource.isFile) return;
    final file = File(resource.source);
    if (await file.exists()) await file.delete();
  }

  /// Deletes every stored file of a lesson.
  Future<void> deleteLessonFiles(String lessonId) async {
    final lessonDir = Directory(p.join(rootPath, lessonId));
    if (await lessonDir.exists()) await lessonDir.delete(recursive: true);
  }
}
